import Foundation

/// 上游 ArticleSharedTransitionPolicy.kt 的 Swift 对照：专栏共享元素槽位与返回过渡条件。
enum ArticleSharedElementSlot: Equatable { case card, cover, title }

enum ArticleSharedTransitionPolicy {
    static func resolveHistoryArticleCoverAspectRatio() -> Float { 16.0 / 10.0 }
    static func shouldEnableArticleSharedReturn(firstVisibleItemIndex: Int) -> Bool { firstVisibleItemIndex == 0 }

    static func resolveArticleSharedTransitionKey(articleId: Int64, slot: ArticleSharedElementSlot) -> String {
        let normalized = max(articleId, 0)
        switch slot {
        case .card: return "article_card:\(normalized)"
        case .cover: return "article_cover:\(normalized)"
        case .title: return "article_title:\(normalized)"
        }
    }

    static func shouldUseArticleNoOpRouteTransition(cardTransitionEnabled: Bool, sharedTransitionReady: Bool) -> Bool {
        cardTransitionEnabled && sharedTransitionReady
    }
}