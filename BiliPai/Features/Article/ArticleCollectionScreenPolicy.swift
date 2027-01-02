import Foundation

/// 上游 article/ArticleCollectionScreen.kt 的 Swift 对照：文章合集页（合集 web 地址、标题解析、当前篇目标记、复制链接与菜单开关）。
func resolveArticleCollectionWebUrl(collectionId: Int64) -> String {
    "https://www.bilibili.com/read/mobile-readlist/rl\(collectionId)"
}

func resolveArticleCollectionTitle(collectionId: Int64, initialTitle: String, loadedTitle: String?) -> String {
    let trimmed = loadedTitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if !trimmed.isEmpty { return trimmed }
    let initial = initialTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    return initial.isEmpty ? "合集 \(collectionId)" : initial
}

func resolveArticleCollectionMenuActions(collectionId: Int64, currentArticleId: Int64) -> [String] {
    var result = ["复制链接", "在浏览器打开"]
    if currentArticleId > 0 && currentArticleId != collectionId { result.append("当前文章") }
    return result
}

func shouldOpenArticleCollectionExternally(collectionId: Int64) -> Bool { collectionId > 0 }