import Foundation

/// 上游 bangumi/BangumiTimelineScreen.kt 的 Swift 对照：番剧时间表页（按日期分组条目、星期筛选、回到今天、可播状态、空态与骨架）。
struct BangumiTimelineItemSpec: Equatable {
    var seasonId: Int64
    var title: String
    var weekday: Int
    var airTimeLabel: String
    var episodeLabel: String
    var isPlayable: Bool
}

struct BangumiTimelineScreenSpec: Equatable {
    var selectedWeekday: Int
    var items: [BangumiTimelineItemSpec]
    var canJumpToToday: Bool
    var showsEmptyState: Bool
    var showsSkeleton: Bool
}

func resolveBangumiTimelineScreenSpec(items: [(seasonId: Int64, title: String, weekday: Int, airTimeLabel: String, episodeLabel: String, isPlayable: Bool)], selectedWeekday: Int, todayWeekday: Int, isLoading: Bool) -> BangumiTimelineScreenSpec {
    let weekday = min(max(selectedWeekday, 1), 7)
    let filtered = items.filter { $0.weekday == weekday }.map { BangumiTimelineItemSpec(seasonId: $0.seasonId, title: $0.title, weekday: $0.weekday, airTimeLabel: $0.airTimeLabel, episodeLabel: $0.episodeLabel, isPlayable: $0.isPlayable) }
    return BangumiTimelineScreenSpec(selectedWeekday: weekday, items: filtered, canJumpToToday: weekday != todayWeekday, showsEmptyState: !isLoading && filtered.isEmpty, showsSkeleton: isLoading && filtered.isEmpty)
}

func resolveBangumiTimelineSortedItems(_ items: [BangumiTimelineItemSpec]) -> [BangumiTimelineItemSpec] {
    items.sorted { $0.airTimeLabel < $1.airTimeLabel }
}