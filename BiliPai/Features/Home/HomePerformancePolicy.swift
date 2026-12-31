import Foundation

/// 上游 HomePerformancePolicy.kt 的 Swift 对照：首页材质/动效/省流量与预取前置配置。
struct HomePerformanceConfig: Equatable {
    let headerBlurEnabled: Bool
    let bottomBarBlurEnabled: Bool
    let topBarLiquidGlassEnabled: Bool
    let homeSearchLiquidGlassEnabled: Bool
    let bottomBarLiquidGlassEnabled: Bool
    let cardAnimationEnabled: Bool
    let cardTransitionEnabled: Bool
    let isDataSaverActive: Bool
    let preloadAheadCount: Int
    var isAnyLiquidGlassEnabled: Bool { topBarLiquidGlassEnabled || homeSearchLiquidGlassEnabled || bottomBarLiquidGlassEnabled }
}

enum HomePerformancePolicy {
    static func resolveHomePreloadAheadCount(isDataSaverActive: Bool, normalPreloadAheadCount: Int) -> Int {
        if isDataSaverActive { return 0 }
        return min(max(normalPreloadAheadCount, 0), 2)
    }

    static func resolveHomeCoverPreloadRange(isDataSaverActive: Bool, isScrollInProgress: Bool, lastVisibleIndex: Int, totalItemCount: Int, preloadAheadCount: Int) -> ClosedRange<Int>? {
        if isDataSaverActive || isScrollInProgress || lastVisibleIndex < 0 || lastVisibleIndex >= totalItemCount { return nil }
        let effectiveAheadCount = resolveHomePreloadAheadCount(isDataSaverActive: false, normalPreloadAheadCount: preloadAheadCount)
        if effectiveAheadCount <= 0 { return nil }
        let preloadStart = min(max(lastVisibleIndex + 1, 0), totalItemCount)
        let preloadEndExclusive = min(preloadStart + effectiveAheadCount, totalItemCount)
        if preloadStart >= preloadEndExclusive { return nil }
        return preloadStart...(preloadEndExclusive - 1)
    }

    static func resolveHomePerformanceConfig(supportsIndependentLiquidGlass: Bool = true, headerBlurEnabled: Bool, bottomBarBlurEnabled: Bool, topBarLiquidGlassEnabled: Bool, homeSearchLiquidGlassEnabled: Bool = false, bottomBarLiquidGlassEnabled: Bool, androidNativeLiquidGlassEnabled: Bool = true, cardAnimationEnabled: Bool, cardTransitionEnabled: Bool, isDataSaverActive: Bool, smartVisualGuardEnabled: Bool, normalPreloadAheadCount: Int = 5) -> HomePerformanceConfig {
        let effectiveDataSaver = isDataSaverActive
        let effectiveTopBarLiquidGlass = androidNativeLiquidGlassEnabled && topBarLiquidGlassEnabled
        let effectiveHomeSearchLiquidGlass = androidNativeLiquidGlassEnabled && homeSearchLiquidGlassEnabled
        let effectiveBottomBarLiquidGlass = androidNativeLiquidGlassEnabled && bottomBarLiquidGlassEnabled
        let effectivePreloadAheadCount = resolveHomePreloadAheadCount(isDataSaverActive: effectiveDataSaver, normalPreloadAheadCount: normalPreloadAheadCount)
        return HomePerformanceConfig(headerBlurEnabled: headerBlurEnabled, bottomBarBlurEnabled: bottomBarBlurEnabled, topBarLiquidGlassEnabled: effectiveTopBarLiquidGlass, homeSearchLiquidGlassEnabled: effectiveHomeSearchLiquidGlass, bottomBarLiquidGlassEnabled: effectiveBottomBarLiquidGlass, cardAnimationEnabled: cardAnimationEnabled, cardTransitionEnabled: cardTransitionEnabled, isDataSaverActive: effectiveDataSaver, preloadAheadCount: effectivePreloadAheadCount)
    }
}