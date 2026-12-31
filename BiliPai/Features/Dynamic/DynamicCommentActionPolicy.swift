import Foundation

/// 上游 DynamicCommentActionPolicy.kt 的 Swift 对照：动态评论删除/举报/置顶能力解析。
struct DynamicCommentReply: Equatable {
    var mid: Int64 = 0
    var memberMid: String?
    var root: Int64 = 0
    var isUpTop: Bool = false
}

struct DynamicCommentActionCapabilities: Equatable {
    let canDelete: Bool
    let canReport: Bool
    let canToggleTop: Bool
    let isCurrentlyTop: Bool
}

enum DynamicCommentActionPolicy {
    static func resolveDynamicCommentActionCapabilities(reply: DynamicCommentReply, dynamicAuthorMid: Int64, currentUserMid: Int64?) -> DynamicCommentActionCapabilities {
        let currentMid = max(0, currentUserMid ?? 0)
        let parsedMid = Int64(reply.memberMid ?? "") ?? 0
        let replyAuthorMid = parsedMid > 0 ? parsedMid : reply.mid
        let isDynamicAuthor = currentMid > 0 && currentMid == dynamicAuthorMid
        let isReplyAuthor = currentMid > 0 && currentMid == replyAuthorMid
        return DynamicCommentActionCapabilities(
            canDelete: isReplyAuthor,
            canReport: currentMid > 0 && !isReplyAuthor,
            canToggleTop: isDynamicAuthor && reply.root == 0,
            isCurrentlyTop: reply.isUpTop
        )
    }
}