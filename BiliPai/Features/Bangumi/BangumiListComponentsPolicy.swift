import Foundation

/// 上游 bangumi/ui/list/BangumiListComponents.kt 的 Swift 对照：番剧列表组件（网格列数、卡片封面比例、评分/标签/更新信息、空态与骨架）。
struct BangumiListCardSpec: Equatable {
    var seasonId: Int64
    var title: String
    var coverUrl: String?
    var rating: Float?
    var latestEpisodeLabel: String?
    var tags: [String]
}

struct BangumiListComponentsSpec: Equatable {
    var columns: Int
    var cards: [BangumiListCardSpec]
    var showsEmptyState: Bool
    var showsSkeleton: Bool
    var coverAspectRatio: Float = 3.0 / 4.0
}

func resolveBangumiListComponentsSpec(windowWidthDp: Float, items: [(seasonId: Int64, title: String, coverUrl: String?, rating: Float?, latestEpisodeLabel: String?, tags: [String])], isLoading: Bool) -> BangumiListComponentsSpec {
    let columns: Int = windowWidthDp >= 840 ? 5 : (windowWidthDp >= 600 ? 4 : 3)
    let cards = items.map { BangumiListCardSpec(seasonId: $0.seasonId, title: $0.title, coverUrl: $0.coverUrl, rating: $0.rating, latestEpisodeLabel: $0.latestEpisodeLabel, tags: $0.tags) }
    return BangumiListComponentsSpec(columns: columns, cards: cards, showsEmptyState: !isLoading && cards.isEmpty, showsSkeleton: isLoading && cards.isEmpty)
}

func formatBangumiRating(_ rating: Float?) -> String {
    guard let rating = rating, rating > 0 else { return "暂无评分" }
    return String(format: "%.1f 分", rating)
}