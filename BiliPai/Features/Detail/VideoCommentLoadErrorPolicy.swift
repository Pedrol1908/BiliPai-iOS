import Foundation

/// 上游 video/ui/components/VideoCommentLoadError.kt 的 Swift 对照：评论区加载错误居中排版规范（左右 24dp/上下 16dp/间距 12dp、错误色标题 + 重试按钮）。
struct VideoCommentLoadErrorLayout: Equatable {
    var horizontalPaddingDp: Int = 24
    var verticalPaddingDp: Int = 16
    var contentSpacingDp: Int = 12
    var centeredHorizontally: Bool = true
    var messageRole: String = "error"
    var retryButtonLabel: String = "重试"
}

func resolveVideoCommentLoadErrorLayout() -> VideoCommentLoadErrorLayout { VideoCommentLoadErrorLayout() }

func resolveVideoCommentLoadErrorMessage(_ raw: String) -> String {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "评论加载失败" : trimmed
}

func shouldOfferVideoCommentRetry(message: String, onRetryAvailable: Bool) -> Bool {
    onRetryAvailable && !resolveVideoCommentLoadErrorMessage(message).isEmpty
}