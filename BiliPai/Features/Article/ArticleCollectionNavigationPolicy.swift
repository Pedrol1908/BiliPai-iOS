import Foundation

/// 上游 ArticleCollectionNavigationPolicy.kt 的 Swift 对照：文集文章去重、位置与前后篇。
struct ArticleCollectionNavigationItem: Equatable, Identifiable { let id: Int64 }
struct ArticleCollectionNeighbors: Equatable {
    let previous: ArticleCollectionNavigationItem?
    let next: ArticleCollectionNavigationItem?
    let position: Int?
    let total: Int
}

enum ArticleCollectionNavigationPolicy {
    private static func ordered(_ articles: [ArticleCollectionNavigationItem]) -> [ArticleCollectionNavigationItem] {
        var seen = Set<Int64>()
        return articles.filter { $0.id > 0 && seen.insert($0.id).inserted }
    }

    static func resolveArticleCollectionItemIndex(articles: [ArticleCollectionNavigationItem], articleId: Int64, hasError: Bool = false) -> Int? {
        let list = ordered(articles)
        guard let index = list.firstIndex(where: { $0.id == articleId }) else { return nil }
        return index + 1 + (hasError ? 1 : 0)
    }

    static func resolveArticleCollectionNeighbors(articles: [ArticleCollectionNavigationItem], currentArticleId: Int64) -> ArticleCollectionNeighbors {
        let list = ordered(articles)
        guard let index = list.firstIndex(where: { $0.id == currentArticleId }) else {
            return ArticleCollectionNeighbors(previous: nil, next: nil, position: nil, total: list.count)
        }
        return ArticleCollectionNeighbors(previous: index > 0 ? list[index - 1] : nil, next: index + 1 < list.count ? list[index + 1] : nil, position: index + 1, total: list.count)
    }
}