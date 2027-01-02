import Foundation

/// 上游 article/ArticleUnavailableContentDialog.kt 的 Swift 对照：文章内容失效弹窗（解析内容 ID 与可跳转目标、复制原链接到剪贴板、外部打开）。
struct ArticleUnavailableContentDialogSpec: Equatable {
    var contentId: String?
    var targets: [String]
    var title: String = "内容已失效"
    var canCopyLink: Bool = true
    var canOpenExternal: Bool = true
}

func resolveArticleUnavailableContentId(_ oid: String?) -> String? {
    let trimmed = oid?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? nil : trimmed
}

func resolveArticleUnavailableTargets(contentId: String) -> [String] {
    guard !contentId.isEmpty else { return [] }
    return ["bilibili://article/\(contentId)", "https://www.bilibili.com/read/cv\(contentId)"]
}

func resolveArticleUnavailableDialogSpec(oid: String?) -> ArticleUnavailableContentDialogSpec {
    let contentId = resolveArticleUnavailableContentId(oid)
    return ArticleUnavailableContentDialogSpec(contentId: contentId, targets: resolveArticleUnavailableTargets(contentId: contentId ?? ""))
}