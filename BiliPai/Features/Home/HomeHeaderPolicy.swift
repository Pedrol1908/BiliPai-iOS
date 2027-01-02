import Foundation

/// 上游 home/components/HomeHeader.kt 的 Swift 对照：首页头部（0.10 玻璃 alpha、未读点 -1、36dp 统一控件高度、材质/渲染/表面模式决策、头部淡入与搜索位移、滚动布局折叠公式与置顶 chrome 布局）。
let HOME_HEADER_LIQUID_GLASS_ALPHA: Float = 0.10
let HOME_TOP_RIGHT_BADGE_DOT = -1
let HOME_TOP_EDGE_CONTROL_HEIGHT_DP: Float = 36
let HOME_SKIN_SEARCH_TINT_FRACTION: Float = 0.36

struct HomeHeaderScrollLayoutSpec: Equatable {
    let searchBarHeightPx: Float
    let searchAlpha: Float
    let tabRowHeightPx: Float
    let tabAlpha: Float
}

struct HomeTopPinnedChromeLayoutSpec: Equatable {
    let tabTop: Float
    let searchTop: Float
    let blurHeight: Float
}

func resolveHomeTopChromeMaterialModeSpec(isHeaderBlurEnabled: Bool, isBottomBarBlurEnabled: Bool, isLiquidGlassEnabled: Bool, isProgressiveTopBlurEnabled: Bool = false) -> String {
    if isLiquidGlassEnabled { return "LIQUID_GLASS" }
    if isProgressiveTopBlurEnabled || isHeaderBlurEnabled || isBottomBarBlurEnabled { return "BLUR" }
    return "PLAIN"
}

func resolveHomeTopChromeRenderModeSpec(materialMode: String, isGlassSupported: Bool, hasBackdrop: Bool, hasHazeState: Bool, allowHazeLiquidGlassFallback: Bool = true) -> String {
    if materialMode == "PLAIN" { return "PLAIN" }
    if materialMode == "BLUR" { return "BLUR" }
    if materialMode == "LIQUID_GLASS" {
        if isGlassSupported && hasBackdrop { return "LIQUID_GLASS_BACKDROP" }
        if isGlassSupported && hasHazeState && allowHazeLiquidGlassFallback { return "LIQUID_GLASS_HAZE" }
        if hasHazeState { return "BLUR" }
        return "PLAIN"
    }
    return "PLAIN"
}

func shouldDrawHomeTopSearchLegacyHighlightSpec(presentation: String, useUnifiedTopPanel: Bool, renderMode: String, refractionOverlayAlpha: Float) -> Bool {
    false
}

func resolveHomeTopChromeSurfaceTreatmentSpec(renderMode: String, preferFlatGlass: Bool) -> String {
    if !preferFlatGlass { return "STRUCTURED_GLASS" }
    if renderMode == "LIQUID_GLASS_BACKDROP" || renderMode == "LIQUID_GLASS_HAZE" { return "FLAT_GLASS" }
    return "STRUCTURED_GLASS"
}

func resolveHomeHeaderSurfaceAlphaSpec(isGlassEnabled: Bool, blurEnabled: Bool, blurBackgroundAlpha: Float) -> Float {
    if !blurEnabled { return 1 }
    if isGlassEnabled { return HOME_HEADER_LIQUID_GLASS_ALPHA }
    return blurBackgroundAlpha
}

func resolveHomeTopTabOverlayAlphaSpec(materialMode: String, isTabFloating: Bool, containerAlpha: Float) -> Float {
    if materialMode == "PLAIN" { return isTabFloating ? containerAlpha : 1 }
    return containerAlpha
}

func resolveHomeTopTabVerticalPaddingDpSpec(isTabFloating: Bool) -> Float {
    isTabFloating ? 1 : 0
}

func resolveNonNegativeHomeTopPaddingSpec(_ padding: Float) -> Float {
    max(padding, 0)
}

func resolveHomeTopTabYOffsetDpSpec(isTabFloating: Bool) -> Float {
    isTabFloating ? -2 : 0
}

func resolveHomeTopPinnedChromeLayoutSpec(statusBarHeight: Float, visibleSearchHeight: Float, tabRowHeight: Float, searchToTabsSpacing: Float, isPlainRenderMode: Bool, includeTabInBlur: Bool = true) -> HomeTopPinnedChromeLayoutSpec {
    let visibleSearchBlockHeight = visibleSearchHeight > 0 ? searchToTabsSpacing + visibleSearchHeight : 0
    let visibleChromeHeight = statusBarHeight + visibleSearchBlockHeight + (includeTabInBlur ? tabRowHeight : 0)
    return HomeTopPinnedChromeLayoutSpec(tabTop: statusBarHeight + visibleSearchBlockHeight, searchTop: statusBarHeight, blurHeight: isPlainRenderMode ? 0 : visibleChromeHeight)
}

func resolveHomeTopSearchContentTranslationYPxSpec(searchRevealFraction: Float, searchBarHeightPx: Float) -> Float {
    -max(searchBarHeightPx, 0) * (1 - min(max(searchRevealFraction, 0), 1))
}

func resolveHomeHeaderScrollLayoutSpec(headerOffsetPx: Float, searchBarHeightPx: Float, searchCollapseDistancePx: Float, tabRowHeightPx: Float, isHeaderCollapseEnabled: Bool) -> HomeHeaderScrollLayoutSpec {
    if !isHeaderCollapseEnabled {
        return HomeHeaderScrollLayoutSpec(searchBarHeightPx: searchBarHeightPx, searchAlpha: 1, tabRowHeightPx: tabRowHeightPx, tabAlpha: 1)
    }
    let effectiveCollapseDistancePx = max(searchCollapseDistancePx, searchBarHeightPx)
    let revealFraction: Float
    if effectiveCollapseDistancePx > 0 {
        revealFraction = min(max(1 + headerOffsetPx / effectiveCollapseDistancePx, 0), 1)
    } else {
        revealFraction = 0
    }
    return HomeHeaderScrollLayoutSpec(searchBarHeightPx: max(searchBarHeightPx, 0) * revealFraction, searchAlpha: (revealFraction > 0 && searchBarHeightPx > 0) ? 1 : 0, tabRowHeightPx: tabRowHeightPx, tabAlpha: 1)
}

func resolveHomeTopTabRowHeightSpec(isTabFloating: Bool, dockedTabRowHeight: Float) -> Float {
    isTabFloating ? FLOATING_BOTTOM_BAR_DEFAULT_SHELL_HEIGHT_DP : dockedTabRowHeight
}

func resolveHomeTopRightActionSlotWidthSpec(buttonSize: Float, badgeReservedEndWidth: Float, hasUnreadBadge: Bool) -> Float {
    hasUnreadBadge ? buttonSize + badgeReservedEndWidth : buttonSize
}

func resolveHomeTopRightActionContentDescriptionSpec(actionLabel: String, isInboxAction: Bool, unreadCount: Int, badgeText: String?) -> String {
    if !isInboxAction || unreadCount == 0 { return actionLabel }
    if unreadCount == HOME_TOP_RIGHT_BADGE_DOT { return "\(actionLabel)，有未读消息" }
    guard let badge = badgeText else { return actionLabel }
    return "\(actionLabel)，\(badge) 条未读"
}

func shouldExportHomeTopActionIconThroughLiquidGlassSpec(usesMatchedTopControls: Bool, renderMode: String, hasBackdrop: Bool) -> Bool {
    usesMatchedTopControls && hasBackdrop && (renderMode == "LIQUID_GLASS_BACKDROP" || renderMode == "LIQUID_GLASS_HAZE")
}

func resolveHomeSkinSearchSurfaceTargetAlphaSpec(defaultSurfaceAlpha: Float) -> Float {
    max(defaultSurfaceAlpha, 0.72)
}

func resolveHomeSkinTopTabContentAlphaSpec(explicitForeground: Bool, colorMode: String?, hasTopAtmosphereImage: Bool, darkTheme: Bool, tintLuminance: Float) -> Float {
    if explicitForeground { return 0.96 }
    let mode = (colorMode ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if mode == "light" { return 0.96 }
    if mode == "dark" { return 0.98 }
    if hasTopAtmosphereImage && darkTheme && tintLuminance < 0.55 { return 0.98 }
    return tintLuminance < 0.68 ? 0.98 : 0.96
}

func shouldUseDetachedHomeTopTabDockSpec(presentation: String, liquidGlassEnabled: Bool = true) -> Bool {
    if !liquidGlassEnabled { return false }
    return presentation != "MATERIAL_UNDERLINE"
}