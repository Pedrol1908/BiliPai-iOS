import Foundation

/// 上游 profile/ProfileLayoutPolicy.kt 的 Swift 对照：个人页布局（9 项布局 token 0.36/336/360/0/8/24/16/20/224、4 项卡片 token 148/0.75/56/12、宽屏 0.92 缩放与 800/900/1000 参考屏高、头像 96dp/35dp、名字 147.3dp/1.12、统计顶部 215dp 下限与 30dp 间距、平板横幅/视差/滚动/进度/列数/侧栏宽 320-380·300-356·280-332）。
struct ProfileLayoutTokensSpec: Equatable {
    var heroHeightFraction: Float = 0.36
    var heroMinHeightDp: Int = 336
    var heroMaxHeightDp: Int = 360
    var contentSheetTopOverlapDp: Int = 0
    var contentSheetTopPaddingDp: Int = 8
    var contentSheetBottomPaddingDp: Int = 24
    var heroBottomInsetDp: Int = 16
    var sectionSpacingDp: Int = 20
    var tabletWallpaperRevealHeightDp: Int = 224
}

struct ProfileCardTokensSpec: Equatable {
    var widthDp: Int = 148
    var coverAspectRatio: Float = 0.75
    var metadataHeightDp: Int = 56
    var gapDp: Int = 12
}

let PROFILE_EXPANDED_AVATAR_SIZE_DP: Float = 96
let PROFILE_EXPANDED_AVATAR_TOP_DP: Float = 35
let PROFILE_EXPANDED_NAME_TOP_DP: Float = 147.3
let PROFILE_EXPANDED_NAME_SCALE: Float = 1.12
let PROFILE_TABLET_DYNAMIC_MAX_WIDTH_DP: Float = 640
let PROFILE_TABLET_DYNAMIC_MEDIA_MAX_WIDTH_DP: Float = 320

func resolveProfileReferenceScreenHeightDpSpec(widthSizeClass: String) -> Int {
    switch widthSizeClass {
    case "Medium": return 900
    case "Expanded", "Large", "ExtraLarge": return 1000
    default: return 800
    }
}

func resolveProfileHeroHeightDpSpec(screenHeightDp: Int, widthSizeClass: String = "Compact") -> Float {
    let tokens = ProfileLayoutTokensSpec()
    let widthScale: Float = widthSizeClass == "Compact" ? 1 : 0.92
    let raw = Float(screenHeightDp) * tokens.heroHeightFraction * widthScale
    return min(max(raw, Float(tokens.heroMinHeightDp)), Float(tokens.heroMaxHeightDp))
}

func resolveProfileTopBannerHeightDpSpec(widthSizeClass: String, screenHeightDp: Int? = nil) -> Float {
    resolveProfileHeroHeightDpSpec(screenHeightDp: screenHeightDp ?? resolveProfileReferenceScreenHeightDpSpec(widthSizeClass: widthSizeClass), widthSizeClass: widthSizeClass)
}

func resolveProfileTabletWallpaperRevealHeightDpSpec(useSplitLayout: Bool, hasWallpaper: Bool) -> Int {
    (useSplitLayout && hasWallpaper) ? ProfileLayoutTokensSpec().tabletWallpaperRevealHeightDp : 0
}

func resolveProfileCardCoverHeightDpSpec(_ cardTokens: ProfileCardTokensSpec = ProfileCardTokensSpec()) -> Float {
    Float(cardTokens.widthDp) / cardTokens.coverAspectRatio
}

func resolveProfileCardHeightDpSpec(_ cardTokens: ProfileCardTokensSpec = ProfileCardTokensSpec()) -> Float {
    resolveProfileCardCoverHeightDpSpec(cardTokens) + Float(cardTokens.metadataHeightDp)
}

func resolveProfileAvatarSizePxSpec(density: Float, expandedFraction: Float, circularCutoutWidthPx: Float) -> Float {
    let endSizePx: Float = circularCutoutWidthPx > 0 ? circularCutoutWidthPx * 0.5 : 24 * density
    return endSizePx + (PROFILE_EXPANDED_AVATAR_SIZE_DP * density - endSizePx) * min(max(expandedFraction, 0), 1)
}

func resolveProfileIdentityStatsTopPxSpec(statusBarTopPx: Float, density: Float, nameHeightPx: Float, uidHeightPx: Float) -> Float {
    statusBarTopPx + max(215 * density, PROFILE_EXPANDED_NAME_TOP_DP * density + nameHeightPx * PROFILE_EXPANDED_NAME_SCALE + uidHeightPx + 30 * density)
}

func resolveProfileTabletBannerHeightDpSpec(topBarInsetDp: Float, revealHeightDp: Int) -> Float {
    if revealHeightDp <= 0 { return 0 }
    return max(topBarInsetDp, 0) + Float(revealHeightDp)
}

func resolveProfileTabletBannerParallaxShiftPxSpec(scrollOffsetPx: Float, bannerHeightPx: Float) -> Float {
    if bannerHeightPx <= 0 || scrollOffsetPx <= 0 { return 0 }
    return -min(scrollOffsetPx * 0.35, bannerHeightPx * 0.45)
}

func resolveProfileTabletScrollOffsetPxSpec(railScrollPx: Int, feedScrollPx: Float) -> Float {
    let rail = Float(max(railScrollPx, 0))
    let feed: Float = feedScrollPx.isFinite ? max(feedScrollPx, 0) : 0
    return max(rail, feed)
}

func resolveProfileTabletFeedScrollOffsetPxSpec(bodyItemOffsetPx: Int?, stickyHeaderHeightPx: Int) -> Float {
    guard let body = bodyItemOffsetPx, stickyHeaderHeightPx >= 0 else { return 0 }
    return Float(max(stickyHeaderHeightPx - body, 0))
}

func resolveProfileTabletTopChromeProgressSpec(scrollOffsetPx: Float, fadeRangePx: Float) -> Float {
    if fadeRangePx <= 0 { return 0 }
    return min(max(scrollOffsetPx / fadeRangePx, 0), 1)
}

func resolveProfileFavoriteGridColumnsSpec(paneWidthDp: Float) -> Int {
    paneWidthDp >= 520 ? 2 : 1
}

func resolveProfileTabletRailWidthBoundsDpSpec(windowWidthDp: Int) -> (lower: Int, upper: Int) {
    if windowWidthDp >= 1000 { return (320, 380) }
    if windowWidthDp >= 720 { return (300, 356) }
    return (280, 332)
}