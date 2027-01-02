import Foundation

/// 上游 audio/screen/PodcastListenPlayerPage.kt 的 Swift 对照：播客收听页（展开/紧凑横屏/普通三布局的内边距 16/36/56/18dp、状态栏与导航栏内边距开关、12dp 紧凑间距与 SpaceBetween 排布）。
let PODCAST_LISTEN_DEFAULT_SHOW_SUBTITLE_OVERLAY = true
let PODCAST_LISTEN_DEFAULT_INCLUDE_ARTWORK = true
let PODCAST_LISTEN_DEFAULT_IS_ACTIVE_SLOT = true

struct PodcastListenPlayerLayoutMetricsSpec: Equatable {
    let horizontalPaddingDp: Float
    let topPaddingDp: Float
    let bottomPaddingDp: Float
    let appliesStatusBarPadding: Bool
    let appliesNavigationBarPadding: Bool
    let isVerticalScroll: Bool
    let compactVerticalSpacingDp: Float
    let usesSpaceBetween: Bool
}

func resolvePodcastListenPlayerLayoutMetricsSpec(chromeHorizontalPaddingDp: Float, isExpandedLayout: Bool = false, isCompactLandscape: Bool = false) -> PodcastListenPlayerLayoutMetricsSpec {
    let horizontal: Float = isExpandedLayout ? 16 : chromeHorizontalPaddingDp
    let top: Float = isCompactLandscape ? 0 : (isExpandedLayout ? 36 : 56)
    let bottom: Float = isExpandedLayout ? 16 : 18
    return PodcastListenPlayerLayoutMetricsSpec(
        horizontalPaddingDp: horizontal,
        topPaddingDp: top,
        bottomPaddingDp: bottom,
        appliesStatusBarPadding: !isExpandedLayout && !isCompactLandscape,
        appliesNavigationBarPadding: !isExpandedLayout,
        isVerticalScroll: isCompactLandscape,
        compactVerticalSpacingDp: isCompactLandscape ? 12 : 0,
        usesSpaceBetween: !isCompactLandscape
    )
}