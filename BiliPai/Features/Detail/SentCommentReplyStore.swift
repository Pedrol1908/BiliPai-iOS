import Foundation

/// 上游 comment/SentCommentReplyStore.kt 的 Swift 对照：按评论主体暂存已发送根评论/楼中楼预览、计数与删除/反应合并。
struct SentReplyItem: Equatable {
    let rpid: Int64
    let root: Int64
    var count: Int
    var rcount: Int
    var replies: [SentReplyItem]
    var action: Int?
    var like: Int?

    init(rpid: Int64, root: Int64 = 0, count: Int = 0, rcount: Int = 0, replies: [SentReplyItem] = [], action: Int? = nil, like: Int? = nil) {
        self.rpid = rpid
        self.root = root
        self.count = count
        self.rcount = rcount
        self.replies = replies
        self.action = action
        self.like = like
    }
}

final class SentCommentReplyStore {
    private struct Preview {
        let replies: [SentReplyItem]
        let count: Int
        let rcount: Int
    }
    private var rootOrder: [Int64] = []
    private var roots: [Int64: SentReplyItem] = [:]
    private var previews: [Int64: Preview] = [:]
    private var knownRoots: [Int64: SentReplyItem] = [:]
    private var removedRoots: Set<Int64> = []
    private var removedReplies: Set<Int64> = []

    func clear() {
        rootOrder.removeAll(); roots.removeAll(); previews.removeAll(); knownRoots.removeAll(); removedRoots.removeAll(); removedReplies.removeAll()
    }

    func record(reply: SentReplyItem, currentReplies: [SentReplyItem]) -> Bool {
        if removedReplies.contains(reply.rpid) || removedRoots.contains(reply.rpid) || removedRoots.contains(reply.root) { return false }
        if reply.root == 0 {
            let alreadyLoaded = currentReplies.contains { $0.rpid == reply.rpid }
            if roots[reply.rpid] != nil { return false }
            roots[reply.rpid] = reply
            rootOrder.append(reply.rpid)
            return !alreadyLoaded
        }
        let root = currentReplies.first { $0.rpid == reply.root }
        if let root { knownRoots[reply.root] = root }
        let previous = previews[reply.root]
        let alreadySent = previous?.replies.contains { $0.rpid == reply.rpid } ?? false
        let alreadyLoaded = root?.replies.contains { $0.rpid == reply.rpid } ?? false
        let increment = (alreadySent || alreadyLoaded) ? 0 : 1
        let filteredPrevious = (previous?.replies ?? []).filter { $0.rpid != reply.rpid }
        previews[reply.root] = Preview(replies: [reply] + filteredPrevious, count: max(root?.count ?? 0, previous?.count ?? 0) + increment, rcount: max(root?.rcount ?? 0, previous?.rcount ?? 0) + increment)
        return increment > 0
    }

    func merge(replies: [SentReplyItem]) -> [SentReplyItem] {
        if roots.isEmpty && previews.isEmpty && removedRoots.isEmpty && removedReplies.isEmpty { return replies }
        let remoteIds = Set(replies.map { $0.rpid })
        let localRoots = rootOrder.reversed().compactMap { roots[$0] }.filter { !remoteIds.contains($0.rpid) }
        let combined = localRoots + replies
        return combined.filter { !removedRoots.contains($0.rpid) }.map { root in
            let local = previews[root.rpid]
            let remotePreview = root.replies
            let removedCount = remotePreview.filter { removedReplies.contains($0.rpid) }.count
            if local == nil && removedCount == 0 { return root }
            var seen: Set<Int64> = []
            var mergedReplies: [SentReplyItem] = []
            for item in (local?.replies ?? []) + remotePreview where !removedReplies.contains(item.rpid) {
                if seen.insert(item.rpid).inserted { mergedReplies.append(item) }
            }
            var updated = root
            updated.replies = mergedReplies
            updated.count = max(max(root.count - removedCount, 0), local?.count ?? 0)
            updated.rcount = max(max(root.rcount - removedCount, 0), local?.rcount ?? 0)
            return updated
        }
    }

    func isReplyRemoved(_ rpid: Int64) -> Bool { removedReplies.contains(rpid) }
    func isRootRemoved(_ rpid: Int64) -> Bool { removedRoots.contains(rpid) }

    func repliesFor(rootId: Int64) -> [SentReplyItem] {
        Array((previews[rootId]?.replies ?? []).reversed())
    }

    func rootFor(rootId: Int64) -> SentReplyItem? {
        if isRootRemoved(rootId) { return nil }
        guard let root = knownRoots[rootId] ?? roots[rootId] else { return nil }
        return merge(replies: [root]).first { $0.rpid == rootId }
    }

    func remoteTargetReplyId(rootId: Int64, targetReplyId: Int64) -> Int64 {
        previews[rootId]?.replies.contains { $0.rpid == targetReplyId } == true ? 0 : targetReplyId
    }

    private func updateReply(_ reply: SentReplyItem, rpid: Int64, action: Int, like: Int) -> SentReplyItem {
        var updated = reply
        if reply.rpid == rpid { updated.action = action; updated.like = like }
        if !reply.replies.isEmpty { updated.replies = reply.replies.map { updateReply($0, rpid: rpid, action: action, like: like) } }
        return updated
    }

    func updateReaction(rpid: Int64, action: Int, like: Int) {
        for key in Array(roots.keys) { if let reply = roots[key] { roots[key] = updateReply(reply, rpid: rpid, action: action, like: like) } }
        for key in Array(knownRoots.keys) { if let reply = knownRoots[key] { knownRoots[key] = updateReply(reply, rpid: rpid, action: action, like: like) } }
        for key in Array(previews.keys) { if let preview = previews[key] { previews[key] = Preview(replies: preview.replies.map { updateReply($0, rpid: rpid, action: action, like: like) }, count: preview.count, rcount: preview.rcount) } }
    }

    func removeRoot(rpid: Int64) {
        removedRoots.insert(rpid)
        roots.removeValue(forKey: rpid)
        previews.removeValue(forKey: rpid)
        knownRoots.removeValue(forKey: rpid)
    }

    func removeReply(rootId: Int64, rpid: Int64) {
        if !removedReplies.insert(rpid).inserted { return }
        if let root = knownRoots[rootId] {
            var updated = root
            updated.replies = root.replies.filter { $0.rpid != rpid }
            updated.count = max(root.count - 1, 0)
            updated.rcount = max(root.rcount - 1, 0)
            knownRoots[rootId] = updated
        }
        if let preview = previews[rootId] {
            previews[rootId] = Preview(replies: preview.replies.filter { $0.rpid != rpid }, count: max(preview.count - 1, 0), rcount: max(preview.rcount - 1, 0))
        }
    }
}

final class SentCommentReplyStores {
    private var account: String? = nil
    private var order: [(oid: Int64, type: Int)] = []
    private var subjects: [String: SentCommentReplyStore] = [:]

    private func key(_ oid: Int64, _ type: Int) -> String { "\(oid):\(type)" }

    func forSubject(oid: Int64, type: Int, account: String?) -> SentCommentReplyStore {
        if self.account != account {
            subjects.removeAll(); order.removeAll(); self.account = account
        }
        let k = key(oid, type)
        if let existing = subjects[k] {
            order.removeAll { $0.oid == oid && $0.type == type }
            order.append((oid, type))
            return existing
        }
        if subjects.count >= 12, let oldest = order.first {
            order.removeFirst()
            subjects.removeValue(forKey: key(oldest.oid, oldest.type))
        }
        let store = SentCommentReplyStore()
        subjects[k] = store
        order.append((oid, type))
        return store
    }

    func clear() { subjects.removeAll(); order.removeAll(); account = nil }
}