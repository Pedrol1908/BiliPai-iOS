import Foundation

/// 上游 video/ui/components/EpisodeListNavigationActions.kt 的 Swift 对照：合集/分 P 列表回顶/回底预跳索引、边界回弹参数与按钮可用性。
let EPISODE_LIST_REBOUND_IMPULSE_DP: Float = 260
let EPISODE_LIST_REBOUND_DAMPING: Float = 0.6
let EPISODE_LIST_REBOUND_STIFFNESS: Float = 420

struct EpisodeListNavigationAvailability: Equatable {
    let canScrollTop: Bool
    let canScrollBottom: Bool
    let canLocateCurrent: Bool
}

func resolveEpisodeListNavigationAvailability(hasItems: Bool = true, hasCurrent: Bool = true) -> EpisodeListNavigationAvailability {
    EpisodeListNavigationAvailability(canScrollTop: hasItems, canScrollBottom: hasItems, canLocateCurrent: hasCurrent)
}

/// 回底前先跳到视口前的预跳索引，避免长列表一次动画跨过过多条目。
func resolveEpisodeListPreJumpIndex(lastIndex: Int, visibleCount: Int, firstVisibleIndex: Int) -> Int? {
    if lastIndex < 0 { return nil }
    let safeVisibleCount = max(visibleCount, 1)
    let candidate = lastIndex - safeVisibleCount - 2
    return candidate > firstVisibleIndex + 4 ? candidate : nil
}

func shouldTriggerEpisodeListRebound(reduceMotion: Bool) -> Bool {
    !reduceMotion
}

func episodeListReboundDirection(scrollToBottom: Bool) -> Float {
    scrollToBottom ? -1 : 1
}