import Foundation

/// 上游 ReplyPreviewReactionViewModel.kt 的 Swift 对照：预览/详情共用点赞点踩缓存（512 条 LRU、乐观更新、失败回滚与 pending 去重）。
struct PreviewReplyReaction: Equatable {
    var action: Int
    var likeCount: Int
}

struct ReplyPreviewReactionKey: Hashable {
    let account: String
    let oid: Int64
    let type: Int
    let rpid: Int64
}

final class ReplyPreviewReactionStore {
    private let maxCachedReactions = 512
    private let lock = NSLock()
    private var reactions: [ReplyPreviewReactionKey: PreviewReplyReaction] = [:]
    private var order: [ReplyPreviewReactionKey] = []
    private var pending: Set<ReplyPreviewReactionKey> = []

    private func recordReaction(_ key: ReplyPreviewReactionKey, _ value: PreviewReplyReaction) {
        reactions[key] = value
        order.removeAll { $0 == key }
        order.append(key)
        while reactions.count > maxCachedReactions, !order.isEmpty {
            let evicted = order.removeFirst()
            if evicted != key && !pending.contains(evicted) { reactions.removeValue(forKey: evicted) }
        }
    }

    func reaction(for key: ReplyPreviewReactionKey) -> PreviewReplyReaction? {
        lock.lock(); defer { lock.unlock() }
        return reactions[key]
    }

    func react(key: ReplyPreviewReactionKey, itemAction: Int, itemLike: Int, like: Bool, currentAccount: () -> String, perform: (Int) async throws -> Void, onError: @escaping (String) -> Void, onLikeConfirmed: @escaping (Bool) -> Void = { _ in }) async {
        if currentAccount() != key.account { return }
        lock.lock()
        if pending.contains(key) { lock.unlock(); return }
        pending.insert(key)
        let before = reactions[key] ?? PreviewReplyReaction(action: itemAction, likeCount: itemLike)
        let target = like ? 1 : 2
        let action = before.action == target ? 0 : target
        let count = before.likeCount + (action == 1 ? 1 : 0) - (before.action == 1 ? 1 : 0)
        recordReaction(key, PreviewReplyReaction(action: action, likeCount: count))
        lock.unlock()
        do {
            try await perform(action)
            if like && currentAccount() == key.account { onLikeConfirmed(action == 1) }
        } catch {
            lock.lock()
            recordReaction(key, before)
            lock.unlock()
            if currentAccount() == key.account { onError(error.localizedDescription.isEmpty ? "操作失败，请重试" : error.localizedDescription) }
        }
        lock.lock()
        pending.remove(key)
        lock.unlock()
    }
}

final class ReplyPreviewReactionViewModel {
    let store = ReplyPreviewReactionStore()

    func reaction(account: String, oid: Int64, type: Int, rpid: Int64) -> PreviewReplyReaction? {
        store.reaction(for: ReplyPreviewReactionKey(account: account, oid: oid, type: type, rpid: rpid))
    }

    func react(account: String, oid: Int64, type: Int, rpid: Int64, itemAction: Int, itemLike: Int, like: Bool, currentAccount: @escaping () -> String, perform: @escaping (Int) async throws -> Void, onError: @escaping (String) -> Void, onLikeConfirmed: @escaping (Bool) -> Void = { _ in }) async {
        await store.react(key: ReplyPreviewReactionKey(account: account, oid: oid, type: type, rpid: rpid), itemAction: itemAction, itemLike: itemLike, like: like, currentAccount: currentAccount, perform: perform, onError: onError, onLikeConfirmed: onLikeConfirmed)
    }
}