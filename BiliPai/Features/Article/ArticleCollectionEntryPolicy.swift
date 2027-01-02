import Foundation

/// 上游 article/ArticleCollectionEntry.kt 的 Swift 对照：文章合集入口卡（合集名、篇数、当前文章高亮、封面与打开合集）。
struct ArticleCollectionEntrySpec: Equatable {
    var collectionId: Int64
    var title: String
    var articleCount: Int
    var currentArticleIndex: Int?
    var coverUrl: String?
    var canOpen: Bool
}

func resolveArticleCollectionEntrySpec(collectionId: Int64, title: String, articleCount: Int, currentArticleId: Int64, articleIds: [Int64], coverUrl: String?) -> ArticleCollectionEntrySpec {
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let index = articleIds.firstIndex(of: currentArticleId)
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return ArticleCollectionEntrySpec(collectionId: collectionId, title: trimmed.isEmpty ? "文章合集" : trimmed, articleCount: max(articleCount, 0), currentArticleIndex: index, coverUrl: url.isEmpty ? nil : url, canOpen: collectionId > 0 && articleCount > 0)
}

func resolveArticleCollectionPositionLabel(currentIndex: Int?, count: Int) -> String {
    guard let currentIndex = currentIndex, count > 0 else { return "共 \(max(count, 0)) 篇" }
    return "第 \(currentIndex + 1)/\(count) 篇"
}