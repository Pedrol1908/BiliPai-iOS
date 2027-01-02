import Foundation

/// 上游 comment/CommentDetailScreen.kt 的 Swift 对照：评论详情页（根评论定位、加载/错误态、浏览器打开链接、返回处理与子回复计数）。
struct CommentDetailScreenSpec: Equatable {
    var rootCommentId: Int64
    var isLoading: Bool
    var error: String?
    var replyCount: Int
    var canOpenInBrowser: Bool
    var handlesBack: Bool = true
    var errorRetryEnabled: Bool
}

func resolveCommentDetailScreenSpec(rootCommentId: Int64, isLoading: Bool, error: String?, replyCount: Int, linkUrl: String?) -> CommentDetailScreenSpec {
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let url = linkUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return CommentDetailScreenSpec(rootCommentId: rootCommentId, isLoading: isLoading, error: trimmed.isEmpty ? nil : trimmed, replyCount: max(replyCount, 0), canOpenInBrowser: !url.isEmpty, errorRetryEnabled: !trimmed.isEmpty)
}

func shouldDismissCommentDetailOnBack() -> Bool { true }