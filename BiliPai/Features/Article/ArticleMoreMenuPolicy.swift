import Foundation

/// 上游 article/ArticleMoreMenu.kt 的 Swift 对照：专栏更多菜单（目录/阅读设置/从头读/复制链接/浏览器打开）与链接门控。
enum ArticleMoreMenuItem: String, CaseIterable, Equatable {
    case outline = "outline", readingSettings = "readingSettings", readFromTop = "readFromTop", copyLink = "copyLink", openInBrowser = "openInBrowser"
}

func resolveArticleMoreMenuUrl(_ articleId: Int64) -> String {
    "https://www.bilibili.com/read/cv\(articleId)"
}

func resolveArticleMoreMenuItems(outlineEnabled: Bool, hasOpenWebCallback: Bool) -> [ArticleMoreMenuItem] {
    var items: [ArticleMoreMenuItem] = [.readingSettings, .readFromTop, .copyLink, .openInBrowser]
    if outlineEnabled { items.insert(.outline, at: 0) }
    return items
}

func isArticleMoreMenuItemEnabled(_ item: ArticleMoreMenuItem, outlineEnabled: Bool) -> Bool {
    item == .outline ? outlineEnabled : true
}

func shouldOpenArticleLinkExternally(hasOpenWebCallback: Bool) -> Bool { !hasOpenWebCallback }

func resolveArticleMoreMenuCopyLabel(articleTitle: String) -> String {
    let trimmed = articleTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "文章链接" : trimmed
}