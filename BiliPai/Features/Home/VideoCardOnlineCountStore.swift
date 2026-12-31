import Foundation

/// 上游 VideoCardOnlineCountStore.kt 的 Swift 对照：卡片在线人数缓存键/展示文本、60 秒 TTL、并发去重与容量清理。
let VIDEO_CARD_ONLINE_COUNT_TTL_MS: Int64 = 60_000
let VIDEO_CARD_ONLINE_COUNT_MAX_ENTRIES = 512

func shouldLoadVideoCardOnlineCount(showOnlineCount: Bool, bvid: String, cid: Int64) -> Bool {
    showOnlineCount && !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && cid > 0
}

func resolveVideoCardOnlineCountText(showOnlineCount: Bool, onlineCount: String) -> String {
    showOnlineCount ? onlineCount.trimmingCharacters(in: .whitespacesAndNewlines) : ""
}

func resolveVideoCardOnlineCountKey(bvid: String, cid: Int64) -> String {
    bvid.trimmingCharacters(in: .whitespacesAndNewlines) + "#" + String(cid)
}

final class VideoCardOnlineCountStore {
    private struct CacheEntry { let text: String; let fetchedAtMs: Int64 }
    private let fetchOnlineCount: (String, Int64) async -> String
    private let nowMs: () -> Int64
    private let ttlMs: Int64
    private let maxEntries: Int
    private let lock = NSLock()
    private var states: [String: String] = [:]
    private var cache: [String: CacheEntry] = [:]
    private var inFlight: Set<String> = []
    private var owners: [String: Int] = [:]

    init(fetchOnlineCount: @escaping (String, Int64) async -> String, nowMs: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) }, ttlMs: Int64 = VIDEO_CARD_ONLINE_COUNT_TTL_MS, maxEntries: Int = VIDEO_CARD_ONLINE_COUNT_MAX_ENTRIES) {
        self.fetchOnlineCount = fetchOnlineCount
        self.nowMs = nowMs
        self.ttlMs = ttlMs
        self.maxEntries = maxEntries
    }

    var stateEntryCount: Int {
        lock.lock(); defer { lock.unlock() }
        return states.count
    }

    func retain(bvid: String, cid: Int64) {
        let key = resolveVideoCardOnlineCountKey(bvid: bvid, cid: cid)
        lock.lock(); defer { lock.unlock() }
        owners[key] = (owners[key] ?? 0) + 1
    }

    func release(bvid: String, cid: Int64) {
        let key = resolveVideoCardOnlineCountKey(bvid: bvid, cid: cid)
        lock.lock()
        if let count = owners[key] {
            if count > 1 { owners[key] = count - 1 } else { owners.removeValue(forKey: key) }
        }
        lock.unlock()
        sweepCachesIfOverCap()
    }

    /// 对应上游 observe 返回的 StateFlow 当前值（Swift 端由调用方按需重新读取）。
    func observe(bvid: String, cid: Int64) -> String {
        let key = resolveVideoCardOnlineCountKey(bvid: bvid, cid: cid)
        lock.lock()
        if states[key] == nil { states[key] = cache[key]?.text ?? "" }
        let value = states[key] ?? ""
        lock.unlock()
        sweepCachesIfOverCap(protectedKey: key)
        return value
    }

    func refreshIfNeeded(bvid: String, cid: Int64) async {
        if !shouldLoadVideoCardOnlineCount(showOnlineCount: true, bvid: bvid, cid: cid) { return }
        let normalizedBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        let key = resolveVideoCardOnlineCountKey(bvid: normalizedBvid, cid: cid)
        lock.lock()
        if states[key] == nil { states[key] = cache[key]?.text ?? "" }
        let currentTimeMs = nowMs()
        if let cached = cache[key], currentTimeMs - cached.fetchedAtMs < ttlMs {
            if states[key] != cached.text { states[key] = cached.text }
            lock.unlock()
            return
        }
        if inFlight.contains(key) { lock.unlock(); return }
        inFlight.insert(key)
        lock.unlock()

        do {
            let text = await fetchOnlineCount(normalizedBvid, cid).trimmingCharacters(in: .whitespacesAndNewlines)
            lock.lock()
            if !text.isEmpty { cache[key] = CacheEntry(text: text, fetchedAtMs: nowMs()) } else { cache.removeValue(forKey: key) }
            states[key] = text
            inFlight.remove(key)
            lock.unlock()
        } catch {
            lock.lock()
            states[key] = ""
            inFlight.remove(key)
            lock.unlock()
        }
        sweepCachesIfOverCap(protectedKey: key)
    }

    private func sweepCachesIfOverCap(protectedKey: String? = nil) {
        lock.lock(); defer { lock.unlock() }
        if cache.count > maxEntries {
            let now = nowMs()
            for key in Array(cache.keys) {
                if let entry = cache[key], now - entry.fetchedAtMs >= ttlMs {
                    cache.removeValue(forKey: key)
                    removeUnsubscribedStateLocked(key: key, protectedKey: protectedKey)
                }
            }
        }
        if cache.count > maxEntries {
            let sorted = cache.sorted { $0.value.fetchedAtMs < $1.value.fetchedAtMs }
            for (key, _) in sorted.prefix(cache.count - maxEntries) {
                cache.removeValue(forKey: key)
                removeUnsubscribedStateLocked(key: key, protectedKey: protectedKey)
            }
        }
        if states.count > maxEntries {
            for key in Array(states.keys) {
                if states.count <= maxEntries { break }
                removeUnsubscribedStateLocked(key: key, protectedKey: protectedKey)
            }
        }
    }

    func trimForBackground() {
        lock.lock(); defer { lock.unlock() }
        cache.removeAll()
        for key in Array(states.keys) { removeUnsubscribedStateLocked(key: key) }
    }

    private func removeUnsubscribedStateLocked(key: String, protectedKey: String? = nil) {
        if key == protectedKey || owners[key] != nil || inFlight.contains(key) { return }
        states.removeValue(forKey: key)
    }
}