import Foundation

/// 上游 video/ui/components/CommentFraudFeedbackHost.kt 的 Swift 对照：评论欺诈/可见性结果反馈宿主（enabled 才收集事件；仅 shadow banned 且有回调时可删除）。
struct CommentFraudEvent: Equatable {
    var oid: Int64
    var type: Int
    var status: String
    var message: String
    var rpid: Int64
}

struct CommentFraudDialogSpec: Equatable {
    var message: String
    var canDeleteComment: Bool
    var deleteTargetRpid: Int64?
}

func shouldCollectCommentFraudEvents(enabled: Bool) -> Bool { enabled }

func resolveCommentFraudDialogSpec(result: CommentFraudEvent?, enabled: Bool, hasDeleteShadowBannedCallback: Bool) -> CommentFraudDialogSpec? {
    guard enabled, let result = result else { return nil }
    let isShadowBanned = result.status.uppercased() == "SHADOW_BANNED"
    let canDelete = isShadowBanned && hasDeleteShadowBannedCallback
    return CommentFraudDialogSpec(message: result.message, canDeleteComment: canDelete, deleteTargetRpid: canDelete ? result.rpid : nil)
}

/// 关闭结果对话框时先清空本地结果再回调 onDismiss。
func shouldClearCommentFraudResultBeforeDismiss() -> Bool { true }