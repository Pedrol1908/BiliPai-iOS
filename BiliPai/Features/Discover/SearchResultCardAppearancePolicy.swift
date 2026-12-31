import Foundation

/// 上游 SearchResultCardAppearancePolicy.kt 的 Swift 对照：搜索视频/结果卡片外观。
enum SearchResultCardSurfaceStyle: Equatable {
    case glass, plain
}

struct SearchVideoCardAppearance: Equatable {
    let glassEnabled: Bool
    let blurEnabled: Bool
    let showCoverGlassBadges: Bool
    let showInfoGlassBadges: Bool
}

struct SearchResultCardAppearance: Equatable {
    let surfaceStyle: SearchResultCardSurfaceStyle
    let containerAlpha: Float
    let borderAlpha: Float
    let tonalElevationDp: Int
    let shadowElevationDp: Int
}

enum SearchResultCardAppearancePolicy {
    static func resolveCardBlurEnabled(headerBlurEnabled: Bool, bottomBarBlurEnabled: Bool) -> Bool {
        headerBlurEnabled || bottomBarBlurEnabled
    }

    static func resolveVideoCardAppearance(effectiveLiquidGlassEnabled: Bool, blurEnabled: Bool, showHomeCoverGlassBadges: Bool, showHomeInfoGlassBadges: Bool) -> SearchVideoCardAppearance {
        SearchVideoCardAppearance(glassEnabled: effectiveLiquidGlassEnabled, blurEnabled: blurEnabled, showCoverGlassBadges: false, showInfoGlassBadges: false)
    }

    static func resolveResultCardAppearance(effectiveLiquidGlassEnabled: Bool, supportsIndependentLiquidGlass: Bool, tonalElevationDp: Int) -> SearchResultCardAppearance {
        if effectiveLiquidGlassEnabled && !supportsIndependentLiquidGlass {
            return SearchResultCardAppearance(surfaceStyle: .glass, containerAlpha: 0.96, borderAlpha: 0, tonalElevationDp: tonalElevationDp, shadowElevationDp: 0)
        }
        if effectiveLiquidGlassEnabled {
            return SearchResultCardAppearance(surfaceStyle: .glass, containerAlpha: 0.92, borderAlpha: 0.12, tonalElevationDp: 0, shadowElevationDp: 0)
        }
        if !supportsIndependentLiquidGlass {
            return SearchResultCardAppearance(surfaceStyle: .plain, containerAlpha: 1, borderAlpha: 0, tonalElevationDp: tonalElevationDp, shadowElevationDp: 0)
        }
        return SearchResultCardAppearance(surfaceStyle: .plain, containerAlpha: 1, borderAlpha: 0, tonalElevationDp: tonalElevationDp, shadowElevationDp: 1)
    }
}
