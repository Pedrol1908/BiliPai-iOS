import Foundation

/// 上游 DynamicCommentReplyPolicy.kt 的 Swift 对照：动态评论回复目标、删除/替换与点赞/点踩本地状态。
struct DynamicReplyMember: Equatable {
    var uname: String = ""
}

struct DynamicReplyItem: Equatable {
    var rpid: Int64 = 0
    var root: Int64 = 0
    var rcount: Int = 0
    var count: Int = 0
    var like: Int = 0
    var action: Int = 0
    var member: DynamicReplyMember = DynamicReplyMember()
    var replies: [DynamicReplyItem]? = nil
}

struct DynamicCommentComposerTarget: Equatable {
    let rootRpid: Int64
    let parentRpid: Int64
    let uname: String
}

struct DynamicCommentTarget: Equatable {
    var oid: Int64 = 0
    var type: Int = 0
}

struct DynamicCommentReplyUiState: Equatable {
    var rootReply: DynamicReplyItem? = nil
    var items: [DynamicReplyItem] = []
}

enum DynamicCommentSheetHostContent: Equatable {
    case mainList, threadDetail
}

let DYNAMIC_COMMENT_ROOT_INPUT_HINT = "发一条友善的评论"

enum DynamicCommentReplyPolicy {
    static func canOpenDynamicSubReplies(_ reply: DynamicReplyItem) -> Bool { resolveDynamicSubReplyCount(reply) > 0 }
    static func shouldOpenDynamicCommentThreadOnTap(_ reply: DynamicReplyItem) -> Bool { reply.rpid > 0 }
    static func resolveDynamicCommentSheetHostContent(subReplyVisible: Bool) -> DynamicCommentSheetHostContent { subReplyVisible ? .threadDetail : .mainList }
    static func shouldOpenDynamicCommentsInDetailPage() -> Bool { true }
    static func resolveDynamicSubReplyCount(_ reply: DynamicReplyItem) -> Int { max(reply.rcount, reply.replies?.count ?? 0) }
    static func resolveDynamicCommentCountLabel(_ count: Int) -> String { String(max(count, 0)) + "条回复" }
    static func resolveDynamicCommentEmptyLabel() -> String { "还没有评论" }
    static func resolveDynamicCommentLocationLabel(_ location: String?) -> String? {
        guard let trimmed = location?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }
    static func resolveDynamicCommentReplyTarget(_ reply: DynamicReplyItem) -> DynamicCommentComposerTarget {
        let rootRpid = reply.root > 0 ? reply.root : reply.rpid
        return DynamicCommentComposerTarget(rootRpid: rootRpid, parentRpid: reply.rpid, uname: reply.member.uname)
    }
    static func shouldApplyDynamicSentComment(expectedDynamicId: String, expectedTarget: DynamicCommentTarget, expectedSession: Int64, currentDynamicId: String?, currentTarget: DynamicCommentTarget?, currentSession: Int64) -> Bool {
        expectedSession == currentSession && expectedDynamicId == currentDynamicId && expectedTarget == currentTarget
    }
    static func removeDynamicCommentFromList(_ comments: [DynamicReplyItem], rpid: Int64, rootId: Int64) -> [DynamicReplyItem] {
        comments.compactMap { reply in
            if reply.rpid == rpid { return nil }
            let removedChild = reply.rpid == rootId || (reply.replies ?? []).contains(where: { $0.rpid == rpid })
            var updated = reply
            updated.replies = reply.replies?.filter { $0.rpid != rpid }
            updated.rcount = max(reply.rcount - (removedChild ? 1 : 0), 0)
            updated.count = max(reply.count - (removedChild ? 1 : 0), 0)
            return updated
        }
    }
    static func isDynamicCommentLiked(_ reply: DynamicReplyItem) -> Bool { reply.action == 1 }
    static func resolveDynamicThreadReactionIds(state: DynamicCommentReplyUiState, action: Int) -> Set<Int64> {
        var result = Set<Int64>()
        if let root = state.rootReply, root.action == action { result.insert(root.rpid) }
        for item in state.items where item.action == action { result.insert(item.rpid) }
        return result
    }
    static func updateDynamicCommentReaction(_ reply: DynamicReplyItem, rpid: Int64, action: Int, like: Int) -> DynamicReplyItem {
        var updated = reply.rpid == rpid ? reply : reply
        if reply.rpid == rpid { updated.action = action; updated.like = like }
        if let nested = updated.replies, !nested.isEmpty {
            updated.replies = nested.map { updateDynamicCommentReaction($0, rpid: rpid, action: action, like: like) }
        }
        return updated
    }
    static func applyDynamicCommentLike(_ reply: DynamicReplyItem, toLiked: Bool) -> DynamicReplyItem {
        if isDynamicCommentLiked(reply) == toLiked { return reply }
        var updated = reply
        updated.action = toLiked ? 1 : 0
        updated.like = max(reply.like + (toLiked ? 1 : -1), 0)
        return updated
    }
    static func isDynamicCommentHated(_ reply: DynamicReplyItem) -> Bool { reply.action == 2 }
    static func applyDynamicCommentHate(_ reply: DynamicReplyItem, toHated: Bool) -> DynamicReplyItem {
        if isDynamicCommentHated(reply) == toHated { return reply }
        var updated = reply
        updated.action = toHated ? 2 : 0
        if toHated && reply.action == 1 { updated.like = max(reply.like - 1, 0) }
        return updated
    }
    static func applyDynamicCommentHateInList(_ comments: [DynamicReplyItem], rpid: Int64, toHated: Bool) -> [DynamicReplyItem] {
        if rpid <= 0 { return comments }
        return comments.map { reply in
            var updated = reply.rpid == rpid ? applyDynamicCommentHate(reply, toHated: toHated) : reply
            if let nested = updated.replies, !nested.isEmpty {
                updated.replies = applyDynamicCommentHateInList(nested, rpid: rpid, toHated: toHated)
            }
            return updated
        }
    }
    static func replaceDynamicCommentInList(_ comments: [DynamicReplyItem], replacement: DynamicReplyItem) -> [DynamicReplyItem] {
        comments.map { reply in
            if reply.rpid == replacement.rpid { return replacement }
            var updated = reply
            if let nested = reply.replies { updated.replies = replaceDynamicCommentInList(nested, replacement: replacement) }
            return updated
        }
    }
}