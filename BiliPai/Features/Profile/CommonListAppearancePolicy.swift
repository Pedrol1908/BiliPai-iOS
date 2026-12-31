import Foundation

/// 上游 CommonListAppearancePolicy.kt 的 Swift 对照：通用列表卡片外观/顶栏折叠位移/收藏头部布局。
enum CommonListHeaderCollapseMode: Equatable {
    case alwaysVisible, showAtTopOnly, showOnReverseScroll
}

struct CommonListHomeSettings: Equatable {
    var headerBlurMode: Int = 0
    var isBottomBarBlurEnabled: Bool = false
}

enum AppTopTabPresentation: Equatable {
    case tonalCapsule, materialUnderline, movingCapsule
}

struct AppTopCompactChromeSpec: Equatable {
    var primaryHeightDp: Int = 52
    var chipHeightDp: Int = 34
    var compactChipHeightDp: Int = 30
}

struct AppTopChromePolicy: Equatable {
    var compactChromeSpec: AppTopCompactChromeSpec = AppTopCompactChromeSpec()
    var tabPresentation: AppTopTabPresentation = .tonalCapsule
}

struct CommonListVideoCardAppearance: Equatable {
    let glassEnabled: Bool
    let blurEnabled: Bool
    let showCoverGlassBadges: Bool
    let showInfoGlassBadges: Bool
}

struct CommonListFavoriteHeaderLayout: Equatable {
    let searchBarHeightDp: Int
    let searchBarHorizontalPaddingDp: Int
    let searchBarVerticalPaddingDp: Int
    let browseToggleHeightDp: Int
    let browseToggleIndicatorHeightDp: Int
    let browseToggleLabelFontSizeSp: Int
    let browseToggleHorizontalPaddingDp: Int
    let browseToggleTopPaddingDp: Int
    let folderChipMinHeightDp: Int
    let folderChipHorizontalPaddingDp: Int
    let folderChipRowHorizontalPaddingDp: Int
    let folderChipRowTopPaddingDp: Int
    let folderChipSpacingDp: Int
    let headerBottomPaddingDp: Int
    let headerBackgroundAlphaMultiplier: Float
}

enum CommonListAppearancePolicy {
    static func resolveCommonListSingleColumnMaxWidth() -> Float { 640 }
    static func resolveCommonListGridMinColumnWidth(isExpandedScreen: Bool) -> Int { isExpandedScreen ? 240 : 170 }
    static func resolveFavoriteSubscribedFolderPreviewWidth() -> Int { 112 }

    static func resolveCommonListHeaderBlurEnabled(homeSettings: CommonListHomeSettings) -> Bool {
        homeSettings.headerBlurMode > 0
    }

    static func shouldUseCommonListHeaderLocalBlur(headerBlurEnabled: Bool, globalWallpaperVisible: Bool) -> Bool {
        headerBlurEnabled && !globalWallpaperVisible
    }

    static func shouldUseFloatingCommonListHeaderChrome(isHistoryPage: Bool, isFavoritePage: Bool = false, globalLiquidGlassReuseEnabled: Bool) -> Bool {
        (isHistoryPage || isFavoritePage) && globalLiquidGlassReuseEnabled
    }

    static func resolveCommonListHeaderMaxCollapsePxForMode(collapseMode: CommonListHeaderCollapseMode, fixedTopBarHeightPx: Int, statusBarHeightPx: Float) -> Float {
        collapseMode == .alwaysVisible ? 0 : max(Float(fixedTopBarHeightPx) - statusBarHeightPx, 0)
    }

    static func resolveCommonListViewportTopPadding(headerHeight: Float) -> Float { max(headerHeight, 0) }

    static func resolveCommonListHeaderMaxCollapsePx(headerHeightPx: Int, pinnedDockHeightPx: Int, topInsetPx: Float, retainPinnedDock: Bool) -> Float {
        if !retainPinnedDock { return Float(max(headerHeightPx, 0)) }
        return max(Float(headerHeightPx - pinnedDockHeightPx) - topInsetPx, 0)
    }

    static func resolveHistoryTitleOffsetPx(headerOffsetPx: Float, maxCollapsePx: Float, titleHeightPx: Int) -> Int {
        if titleHeightPx <= 0 || maxCollapsePx <= 0 { return 0 }
        let collapseFraction = min(max(-headerOffsetPx / maxCollapsePx, 0), 1)
        return Int(-Float(titleHeightPx) * collapseFraction)
    }

    static func resolveCommonListHeaderOffsetPx(currentOffsetPx: Float, scrollDeltaYPx: Float, maxCollapsePx: Float, isAtTop: Bool, mode: CommonListHeaderCollapseMode) -> Float {
        if mode == .alwaysVisible || maxCollapsePx <= 0 { return 0 }
        if isAtTop && scrollDeltaYPx >= 0 { return min(max(currentOffsetPx, -maxCollapsePx), 0) }
        if mode == .showAtTopOnly && scrollDeltaYPx > 0 { return min(max(currentOffsetPx, -maxCollapsePx), 0) }
        return min(max(currentOffsetPx + scrollDeltaYPx, -maxCollapsePx), 0)
    }

    static func resolveCommonListHeaderOffsetAfterContentScroll(currentOffsetPx: Float, contentConsumedDeltaYPx: Float, maxCollapsePx: Float, isAtTop: Bool, mode: CommonListHeaderCollapseMode) -> Float {
        resolveCommonListHeaderOffsetPx(currentOffsetPx: currentOffsetPx, scrollDeltaYPx: contentConsumedDeltaYPx, maxCollapsePx: maxCollapsePx, isAtTop: isAtTop, mode: mode)
    }

    static func resolveCommonListHeaderOffsetForSettledContent(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, maxCollapsePx: Float, mode: CommonListHeaderCollapseMode, currentOffsetPx: Float, lastScrollDeltaYPx: Float = 0) -> Float {
        if mode == .alwaysVisible || maxCollapsePx <= 0 { return 0 }
        if firstVisibleItemIndex == 0 && firstVisibleItemScrollOffset == 0 { return 0 }
        if mode == .showOnReverseScroll {
            if lastScrollDeltaYPx > 0 { return 0 }
            if lastScrollDeltaYPx < 0 { return -maxCollapsePx }
            let clamped = min(max(currentOffsetPx, -maxCollapsePx), 0)
            return clamped > -maxCollapsePx / 2 ? 0 : -maxCollapsePx
        }
        return -maxCollapsePx
    }

    static func resolveCommonListVideoCardAppearance(homeSettings: CommonListHomeSettings, liquidGlassEnabled: Bool) -> CommonListVideoCardAppearance {
        let headerBlurEnabled = resolveCommonListHeaderBlurEnabled(homeSettings: homeSettings)
        return CommonListVideoCardAppearance(glassEnabled: liquidGlassEnabled, blurEnabled: headerBlurEnabled || homeSettings.isBottomBarBlurEnabled, showCoverGlassBadges: false, showInfoGlassBadges: false)
    }

    static func resolveCommonListFavoriteHeaderLayout(topChromePolicy: AppTopChromePolicy) -> CommonListFavoriteHeaderLayout {
        let compactChrome = topChromePolicy.compactChromeSpec
        switch topChromePolicy.tabPresentation {
        case .tonalCapsule:
            return CommonListFavoriteHeaderLayout(searchBarHeightDp: compactChrome.primaryHeightDp, searchBarHorizontalPaddingDp: 16, searchBarVerticalPaddingDp: 6, browseToggleHeightDp: compactChrome.primaryHeightDp, browseToggleIndicatorHeightDp: 30, browseToggleLabelFontSizeSp: 14, browseToggleHorizontalPaddingDp: 16, browseToggleTopPaddingDp: 2, folderChipMinHeightDp: compactChrome.chipHeightDp, folderChipHorizontalPaddingDp: 12, folderChipRowHorizontalPaddingDp: 16, folderChipRowTopPaddingDp: 6, folderChipSpacingDp: 8, headerBottomPaddingDp: 6, headerBackgroundAlphaMultiplier: 0.84)
        case .materialUnderline:
            return CommonListFavoriteHeaderLayout(searchBarHeightDp: compactChrome.primaryHeightDp, searchBarHorizontalPaddingDp: 16, searchBarVerticalPaddingDp: 6, browseToggleHeightDp: compactChrome.primaryHeightDp, browseToggleIndicatorHeightDp: 30, browseToggleLabelFontSizeSp: 14, browseToggleHorizontalPaddingDp: 16, browseToggleTopPaddingDp: 2, folderChipMinHeightDp: compactChrome.chipHeightDp, folderChipHorizontalPaddingDp: 12, folderChipRowHorizontalPaddingDp: 16, folderChipRowTopPaddingDp: 6, folderChipSpacingDp: 8, headerBottomPaddingDp: 6, headerBackgroundAlphaMultiplier: 0.86)
        case .movingCapsule:
            return CommonListFavoriteHeaderLayout(searchBarHeightDp: compactChrome.primaryHeightDp, searchBarHorizontalPaddingDp: 16, searchBarVerticalPaddingDp: 6, browseToggleHeightDp: compactChrome.primaryHeightDp, browseToggleIndicatorHeightDp: 30, browseToggleLabelFontSizeSp: 14, browseToggleHorizontalPaddingDp: 16, browseToggleTopPaddingDp: 2, folderChipMinHeightDp: compactChrome.compactChipHeightDp, folderChipHorizontalPaddingDp: 11, folderChipRowHorizontalPaddingDp: 12, folderChipRowTopPaddingDp: 6, folderChipSpacingDp: 8, headerBottomPaddingDp: 4, headerBackgroundAlphaMultiplier: 0.82)
        }
    }
}