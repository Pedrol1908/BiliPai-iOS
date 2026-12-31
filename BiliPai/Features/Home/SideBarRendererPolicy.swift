import Foundation

/// 上游 SideBarRendererPolicy.kt 的 Swift 对照：首页侧边栏渲染器决策、液态玻璃几何、选中进度与点击动作。
enum AppUiStyle: Equatable {
    case material3, miuix
}

enum BottomNavItem: Equatable {
    case home, dynamic, other
}

enum HomeSideBarRenderer: Equatable {
    case liquidGlass, miuixPlatform, material3Native, frostedFallback
}

struct SideBarLiquidGeometry: Equatable {
    let outerWidthDp: Float
    let shellHorizontalPaddingDp: Float
    let shellVerticalPaddingDp: Float
    let itemHeightDp: Float
    let itemSpacingDp: Float
    let indicatorHorizontalInsetDp: Float
    let indicatorVerticalInsetDp: Float
    let shellCornerRadiusDp: Float

    var shellWidthDp: Float { max(outerWidthDp - shellHorizontalPaddingDp * 2, 56) }
    var indicatorWidthDp: Float { max(shellWidthDp - indicatorHorizontalInsetDp * 2, 44) }
    var indicatorHeightDp: Float { max(itemHeightDp - indicatorVerticalInsetDp * 2, 40) }
    var itemSlotHeightDp: Float { itemHeightDp + itemSpacingDp }
}

enum HomeSideBarClickAction: Equatable {
    case navigate, homeDoubleTap
}

enum HomeSideBarRendererPolicy {
    static func resolveHomeSideBarRenderer(liquidGlassEnabled: Bool, usePlatformSideRail: Bool, uiStyle: AppUiStyle, hasUiSkinDecoration: Bool, hasCustomItemColors: Bool) -> HomeSideBarRenderer {
        if liquidGlassEnabled { return .liquidGlass }
        if usePlatformSideRail { return .miuixPlatform }
        if uiStyle == .material3 && !hasUiSkinDecoration && !hasCustomItemColors { return .material3Native }
        return .frostedFallback
    }

    static func resolveSideBarLiquidGeometry(isExpanded: Bool, fontScale: Float = 1) -> SideBarLiquidGeometry {
        let clampedScale = min(max(fontScale, 1), 1.35)
        if isExpanded {
            return SideBarLiquidGeometry(outerWidthDp: 204, shellHorizontalPaddingDp: 8, shellVerticalPaddingDp: 6, itemHeightDp: max(50 * clampedScale, 50), itemSpacingDp: 4, indicatorHorizontalInsetDp: 6, indicatorVerticalInsetDp: 2, shellCornerRadiusDp: 28)
        }
        return SideBarLiquidGeometry(outerWidthDp: 80, shellHorizontalPaddingDp: 8, shellVerticalPaddingDp: 2, itemHeightDp: max(72 * clampedScale, 72), itemSpacingDp: 2, indicatorHorizontalInsetDp: 4, indicatorVerticalInsetDp: 2, shellCornerRadiusDp: 32)
    }

    static func resolveSideBarItemSelectionProgress(itemIndex: Int, indicatorPosition: Float) -> Float {
        min(max(1 - abs(Float(itemIndex) - indicatorPosition), 0), 1)
    }

    static func shouldUseExpandableMiuixSideBar(isExpandedWidthClass: Bool) -> Bool { isExpandedWidthClass }
    static func shouldUseMiuixOfficialSideBarItem(skinIconPath: String?) -> Bool { skinIconPath == nil }

    static func resolveHomeSideBarClickAction(item: BottomNavItem, nowMs: Int64, lastHomeClickMs: Int64, doubleTapWindowMs: Int64 = 300) -> HomeSideBarClickAction {
        if item != .home { return .navigate }
        if lastHomeClickMs > 0 && nowMs - lastHomeClickMs <= doubleTapWindowMs { return .homeDoubleTap }
        return .navigate
    }

    static func resolveDynamicSideBarClickAction(item: BottomNavItem, nowMs: Int64, lastDynamicClickMs: Int64, doubleTapWindowMs: Int64 = 300) -> Bool {
        if item != .dynamic { return false }
        return lastDynamicClickMs > 0 && nowMs - lastDynamicClickMs <= doubleTapWindowMs
    }
}