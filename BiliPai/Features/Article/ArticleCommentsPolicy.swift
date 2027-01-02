import Foundation

/// 上游 article/ArticleComments.kt 的 Swift 对照：文章评论区（排序、计数、点赞/点踩、反诈弹窗挂载、链接与图片点击、加载与空态）。
struct ArticleCommentsSpec: Equatable {
    var articleId: Int64
    var sortMode: String
    var commentCount: Int
    var isLoading: Bool
    var error: String?
    var hasMore: Bool
    var showsEmptyState: Bool
    var supportsImagePreview: Bool = true
    var supportsLinkClick: Bool = true
}

func resolveArticleCommentsSpec(articleId: Int64, sortMode: String, commentCount: Int, isLoading: Bool, error: String?, hasMore: Bool) -> ArticleCommentsSpec {
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return ArticleCommentsSpec(articleId: articleId, sortMode: sortMode, commentCount: max(commentCount, 0), isLoading: isLoading, error: trimmed.isEmpty ? nil : trimmed, hasMore: hasMore, showsEmptyState: !isLoading && trimmed.isEmpty && commentCount == 0)
}

func shouldShowArticleCommentFraudDialog(status: String) -> Bool {
    status != "NORMAL" && !status.isEmpty
}

func resolveArticleCommentLinkTarget(url: String) -> String? {
    let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}