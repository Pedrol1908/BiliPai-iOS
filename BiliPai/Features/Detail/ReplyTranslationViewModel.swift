import Foundation

/// 上游 ReplyTranslationViewModel.kt 的 Swift 对照：会话级评论翻译缓存（最多 256 条 LRU、开关只切显示、pending 去重与异步翻译结果写入）。
struct ReplyTranslationKey: Hashable {
    let oid: Int64
    let type: Int
    let rpid: Int64
}

struct ReplyTranslationState: Equatable {
    var text: String
    var visible: Bool
}

final class ReplyTranslationStore {
    private let maxCachedTranslations = 256
    private let lock = NSLock()
    private var translations: [ReplyTranslationKey: ReplyTranslationState] = [:]
    private var order: [ReplyTranslationKey] = []
    private var pending: Set<ReplyTranslationKey> = []

    private func recordTranslation(_ key: ReplyTranslationKey, _ value: ReplyTranslationState) {
        translations[key] = value
        order.removeAll { $0 == key }
        order.append(key)
        while translations.count > maxCachedTranslations, !order.isEmpty {
            let evicted = order.removeFirst()
            if evicted != key { translations.removeValue(forKey: evicted) }
        }
    }

    func state(for key: ReplyTranslationKey) -> ReplyTranslationState? {
        lock.lock(); defer { lock.unlock() }
        return translations[key]
    }

    func isTranslating(_ key: ReplyTranslationKey) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return pending.contains(key)
    }

    func toggleVisible(_ key: ReplyTranslationKey) {
        lock.lock(); defer { lock.unlock() }
        guard let state = translations[key] else { return }
        recordTranslation(key, ReplyTranslationState(text: state.text, visible: !state.visible))
    }

    private func beginTranslation(_ key: ReplyTranslationKey) -> Bool {
        if pending.contains(key) || translations[key] != nil { return false }
        pending.insert(key)
        return true
    }

    private func finishTranslation(_ key: ReplyTranslationKey) {
        pending.remove(key)
    }

    func translate(key: ReplyTranslationKey, perform: () async throws -> String?, onError: (String) -> Void) async {
        lock.lock()
        let started = beginTranslation(key)
        lock.unlock()
        if !started { return }
        defer { lock.lock(); finishTranslation(key); lock.unlock() }
        do {
            let translated = try await perform()
            if let translated, !translated.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                lock.lock()
                recordTranslation(key, ReplyTranslationState(text: translated, visible: true))
                lock.unlock()
            } else {
                onError("翻译结果为空")
            }
        } catch {
            onError("翻译失败: " + (error.localizedDescription.isEmpty ? "请稍后重试" : error.localizedDescription))
        }
    }
}

final class ReplyTranslationViewModel {
    let store = ReplyTranslationStore()

    func state(oid: Int64, type: Int, rpid: Int64) -> ReplyTranslationState? {
        store.state(for: ReplyTranslationKey(oid: oid, type: type, rpid: rpid))
    }

    func isTranslating(oid: Int64, type: Int, rpid: Int64) -> Bool {
        store.isTranslating(ReplyTranslationKey(oid: oid, type: type, rpid: rpid))
    }

    func toggleVisible(oid: Int64, type: Int, rpid: Int64) {
        store.toggleVisible(ReplyTranslationKey(oid: oid, type: type, rpid: rpid))
    }

    func translate(oid: Int64, type: Int, rpid: Int64, perform: () async throws -> String?, onError: (String) -> Void) async {
        await store.translate(key: ReplyTranslationKey(oid: oid, type: type, rpid: rpid), perform: perform, onError: onError)
    }
}