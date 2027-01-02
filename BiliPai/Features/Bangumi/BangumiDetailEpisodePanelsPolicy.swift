import Foundation

/// 上游 bangumi/ui/detail/BangumiDetailEpisodePanels.kt 的 Swift 对照：番剧详情剧集面板（正片/SP 分组、当前集高亮、倒序、可播判定与分页加载）。
struct BangumiDetailEpisodeItemSpec: Equatable {
    var episodeId: Int64
    var title: String
    var isSpecial: Bool
    var isCurrent: Bool
    var isPlayable: Bool
}

struct BangumiDetailEpisodePanelsSpec: Equatable {
    var panelTitles: [String]
    var items: [BangumiDetailEpisodeItemSpec]
    var currentEpisodeId: Int64?
    var reversed: Bool
    var canLoadMore: Bool
    var showsEmptyState: Bool
}

func resolveBangumiDetailEpisodePanelsSpec(episodes: [(episodeId: Int64, title: String, isSpecial: Bool, isPlayable: Bool)], currentEpisodeId: Int64?, reversed: Bool) -> BangumiDetailEpisodePanelsSpec {
    let items = episodes.map { BangumiDetailEpisodeItemSpec(episodeId: $0.episodeId, title: $0.title, isSpecial: $0.isSpecial, isCurrent: $0.episodeId == currentEpisodeId, isPlayable: $0.isPlayable) }
    let ordered = reversed ? Array(items.reversed()) : items
    return BangumiDetailEpisodePanelsSpec(panelTitles: ["正片", "SP"], items: ordered, currentEpisodeId: currentEpisodeId, reversed: reversed, canLoadMore: false, showsEmptyState: episodes.isEmpty)
}

func resolveBangumiEpisodePlayable(playable: Bool, needsLogin: Bool, loggedIn: Bool) -> Bool { playable && (!needsLogin || loggedIn) }