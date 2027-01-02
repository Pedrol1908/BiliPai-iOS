import Foundation

/// 上游 video/ui/components/CommentFraudDialog.kt 的 Swift 对照：评论反诈检测结果弹窗（按状态分级文案、删除评论/申诉入口、是否点击外部关闭、加载态）。
struct CommentFraudResultDialogSpec: Equatable {
    var status: String
    var title: String
    var message: String
    var canDeleteComment: Bool
    var canAppeal: Bool
    var dismissOnClickOutside: Bool
    var isLoading: Bool
}

func resolveCommentFraudResultDialogSpec(status: String, message: String?, canDelete: Bool, canAppeal: Bool, loading: Bool) -> CommentFraudResultDialogSpec {
    let title: String
    switch status {
    case "NORMAL": title = "评论已发布"
    case "SUSPICIOUS": title = "评论存在风险"
    case "BLOCKED": title = "评论已被拦截"
    default: title = "评论检测结果"
    }
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let fallback: String = status == "NORMAL" ? "评论已正常展示" : "如非本人操作，请修改密码并检查账号安全"
    return CommentFraudResultDialogSpec(status: status, title: title, message: trimmed.isEmpty ? fallback : trimmed, canDeleteComment: canDelete && status != "NORMAL", canAppeal: canAppeal && status != "NORMAL", dismissOnClickOutside: status == "NORMAL", isLoading: loading)
}

func shouldBlockCommentFraudDialogDismissWhileLoading(isLoading: Bool) -> Bool { isLoading }