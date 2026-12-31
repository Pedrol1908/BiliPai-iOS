import Foundation

/// 上游 video/ui/components/ReplyPreviewState.kt 的 Swift 对照：楼中楼预览补拉缓存（账号/主体隔离、60 秒新鲜度、源样本/计数变化失效、128 条上限）。
struct ReplyPreviewCacheKey: Hashable {
    let account: String
    let oid: Int64
    let type: Int
    let rpid: Int64
}

struct ReplyPreviewCacheEntry: Equatable {
    let source: [Int64]
    let count: Int
    let rcount: Int
    let replies: [Int64]
    let atMs: Int64
}

final class ReplyPreviewCache {
    private let nowMs: () -> Int64
    private var entries: [ReplyPreviewCacheKey: ReplyPreviewCacheEntry] = [:]
    private var order: [ReplyPreviewCacheKey] = []

    init(nowMs: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) }) {
        self.nowMs = nowMs
    }

    func get(account: String, oid: Int64, type: Int, rpid: Int64, source: [Int64], count: Int, rcount: Int) -> [Int64]? {
        let key = ReplyPreviewCacheKey(account: account, oid: oid, type: type, rpid: rpid)
        guard let entry = entries[key] else { return nil }
        let fresh = entry.source == source && entry.count == count && entry.rcount == rcount && nowMs() - entry.atMs < 60_000
        if !fresh {
            entries.removeValue(forKey: key)
            order.removeAll { $0 == key }
            return nil
        }
        return entry.replies
    }

    func put(account: String, oid: Int64, type: Int, rpid: Int64, source: [Int64], count: Int, rcount: Int, replies: [Int64]) {
        if replies.count <= source.count { return }
        let now = nowMs()
        for key in Array(entries.keys) {
            if now - (entries[key]?.atMs ?? 0) >= 60_000 {
                entries.removeValue(forKey: key)
                order.removeAll { $0 == key }
            }
        }
        let key = ReplyPreviewCacheKey(account: account, oid: oid, type: type, rpid: rpid)
        entries.removeValue(forKey: key)
        order.removeAll { $0 == key }
        entries[key] = ReplyPreviewCacheEntry(source: source, count: count, rcount: rcount, replies: replies, atMs: now)
        order.append(key)
        while entries.count > 128, let oldest = order.first {
            order.removeFirst()
            entries.removeValue(forKey: oldest)
        }
    }

    func clear() {
        entries.removeAll()
        order.removeAll()
    }
}