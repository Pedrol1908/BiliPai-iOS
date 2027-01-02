import Foundation

/// 上游 video/ui/pager/PortraitVideoPager.kt 的 Swift 对照：竖屏视频 Pager（首屏索引：同 bvid→0、推荐命中→idx+1；交互门控 aid>0 且 bvid 非空；活动 aid 保底；悬浮层显隐与点击翻转；收藏动作长按/快速收藏判定与暂停中心指示器 72/36dp、0.45/0.92、120ms 淡入淡出）。
let PORTRAIT_PAGER_PAUSED_INDICATOR_SIZE_DP: Float = 72
let PORTRAIT_PAGER_PAUSED_ICON_SIZE_DP: Float = 36
let PORTRAIT_PAGER_PAUSED_FALLBACK_ALPHA: Float = 0.45
let PORTRAIT_PAGER_PAUSED_ICON_TINT_ALPHA: Float = 0.92
let PORTRAIT_PAGER_PAUSED_FADE_MS: Int = 120

enum PortraitFavoriteActionSpec: String, Equatable {
    case openFavoriteFolders
    case toggleFavorite
}

func resolvePortraitInitialPageIndexSpec(initialBvid: String, initialInfoBvid: String, recommendations: [String]) -> Int {
    if initialBvid == initialInfoBvid { return 0 }
    guard let index = recommendations.firstIndex(of: initialBvid) else { return 0 }
    return index + 1
}

func shouldHandlePortraitVideoInteractionSpec(isCurrentPage: Bool, aid: Int64, bvid: String) -> Bool {
    isCurrentPage && aid > 0 && !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolvePortraitActiveAidSpec(isPlayerReadyForThisVideo: Bool, itemAid: Int64, currentPlayingAid: Int64) -> Int64 {
    if isPlayerReadyForThisVideo && currentPlayingAid > 0 { return currentPlayingAid }
    return max(itemAid, 0)
}

func resolvePortraitOverlayControlsVisibleSpec(portraitOverlayVisible: Bool, showDetailSheet: Bool, otherSheetVisible: Bool = false) -> Bool {
    portraitOverlayVisible && !showDetailSheet && !otherSheetVisible
}

func resolvePortraitOverlayVisibilityAfterTapSpec(currentlyVisible: Bool) -> Bool {
    !currentlyVisible
}

func resolvePortraitFavoriteActionSpec(isLongPress: Bool, quickSaveDefaultFolder: Bool) -> PortraitFavoriteActionSpec {
    if isLongPress { return .openFavoriteFolders }
    if quickSaveDefaultFolder { return .toggleFavorite }
    return .openFavoriteFolders
}