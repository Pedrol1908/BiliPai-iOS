import Foundation

/// 上游 ArticleInteractionPolicy.kt 的 Swift 对照：专栏互动计数格式化与详情种子合并。
struct ArticleStatsSnapshot: Equatable {
    var view: Int64?
    var like: Int64?
    var favorite: Int64?
    var reply: Int64?
    var share: Int64?
}

enum ArticleInteractionPolicy {
    static func formatArticleActionCount(_ count: Int64, formatter: (Int64) -> String) -> String {
        formatter(count)
    }

    static func mergeArticleInteractionStats(primary: ArticleStatsSnapshot?, seed: ArticleStatsSnapshot?) -> ArticleStatsSnapshot? {
        guard var merged = primary else { return seed }
        if merged.view == nil { merged.view = seed?.view }
        if merged.like == nil { merged.like = seed?.like }
        if merged.favorite == nil { merged.favorite = seed?.favorite }
        if merged.reply == nil { merged.reply = seed?.reply }
        if merged.share == nil { merged.share = seed?.share }
        return merged
    }
}