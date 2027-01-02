import Foundation

/// 上游 bangumi/ui/player/BangumiEpisodeChoices.kt 的 Swift 对照：番剧选集（剧集列表、当前集高亮、宽屏两列、来源切换与滚动定位当前集）。
struct BangumiEpisodeChoicesSpec: Equatable {
    var episodes: [String]
    var currentIndex: Int
    var columns: Int
    var sourceIndex: Int
    var sourceNames: [String]
    var scrollsToCurrent: Bool
    var currentTitle: String
}

func resolveBangumiEpisodeChoicesSpec(episodes: [String], currentIndex: Int, sourceNames: [String], selectedSource: Int, isWideLayout: Bool) -> BangumiEpisodeChoicesSpec {
    let count = episodes.count
    let clamped = min(max(currentIndex, 0), max(count - 1, 0))
    let source = min(max(selectedSource, 0), max(sourceNames.count - 1, 0))
    return BangumiEpisodeChoicesSpec(episodes: episodes, currentIndex: clamped, columns: isWideLayout ? 2 : 1, sourceIndex: source, sourceNames: sourceNames, scrollsToCurrent: count > 0, currentTitle: count > 0 ? episodes[clamped] : "")
}

func shouldReloadBangumiEpisodesOnSourceSwitch(previousSource: Int, newSource: Int) -> Bool { previousSource != newSource }