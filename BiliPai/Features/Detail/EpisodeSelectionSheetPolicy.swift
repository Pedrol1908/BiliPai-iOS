import Foundation

/// 上游 video/ui/components/EpisodeSelectionSheet.kt 的 Swift 对照：选集面板（剧集列表、当前集高亮、倒序开关、分组展开与拖动高度/关闭）。
struct EpisodeSelectionSheetSpec: Equatable {
    var visible: Bool
    var episodes: [String]
    var currentIndex: Int
    var reversed: Bool
    var expanded: Bool
    var orderedEpisodes: [String]
    var currentLabel: String
}

func resolveEpisodeSelectionSheetSpec(visible: Bool, episodes: [String], currentIndex: Int, reversed: Bool, expanded: Bool) -> EpisodeSelectionSheetSpec {
    let ordered = reversed ? Array(episodes.reversed()) : episodes
    let label = episodes.indices.contains(currentIndex) ? episodes[currentIndex] : ""
    return EpisodeSelectionSheetSpec(visible: visible, episodes: episodes, currentIndex: min(max(currentIndex, 0), max(episodes.count - 1, 0)), reversed: reversed, expanded: expanded, orderedEpisodes: ordered, currentLabel: label)
}

func shouldDismissEpisodeSelectionSheetOnEpisodeSelect() -> Bool { true }
func resolveEpisodeIndexInSelection(ordered: [String], selected: String) -> Int? { ordered.firstIndex(of: selected) }