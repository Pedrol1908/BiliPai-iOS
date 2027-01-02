import Foundation

/// 上游 home/components/BottomBar.kt 的 Swift 对照：底栏（13 个导航项与别名、查找键 7+ 派生、MD3 浮动 chrome 50/36/12/12/1、浮宽/槽宽/中心 X 公式、搜索胶囊/底栏布局、52dp 原生 miuix 高、96ms 折射保持与 -1 角标点）。
let BOTTOM_BAR_DYNAMIC_BADGE_DOT = -1
let BOTTOM_BAR_REFRACTION_IDLE_HOLD_MS: Int64 = 96
let BOTTOM_BAR_SEARCH_TOP_THRESHOLD_PX: Float = 32
let BOTTOM_BAR_TRANSIENT_ALPHA_THRESHOLD: Float = 0.001
let BILIPAI_FLOATING_BOTTOM_BAR_MIN_WIDTH_DP: Float = 150
let BILIPAI_BOTTOM_BAR_NATIVE_MIUIX_HEIGHT_DP: Float = 52

struct BottomNavItemSpec: Equatable {
    let name: String
    let label: String
    let legacyAliases: [String]
}

let BOTTOM_NAV_ITEMS_SPEC: [BottomNavItemSpec] = [
    BottomNavItemSpec(name: "HOME", label: "推荐", legacyAliases: []),
    BottomNavItemSpec(name: "DYNAMIC", label: "动态", legacyAliases: []),
    BottomNavItemSpec(name: "STORY", label: "刷视频", legacyAliases: []),
    BottomNavItemSpec(name: "HISTORY", label: "历史", legacyAliases: ["历史记录"]),
    BottomNavItemSpec(name: "LISTEN_VIDEO", label: "听视频", legacyAliases: ["音乐"]),
    BottomNavItemSpec(name: "PROFILE", label: "我的", legacyAliases: ["个人中心"]),
    BottomNavItemSpec(name: "FAVORITE", label: "收藏", legacyAliases: ["收藏夹"]),
    BottomNavItemSpec(name: "FAVORITE_SUBSCRIBED", label: "合集订阅", legacyAliases: ["订阅合集", "订阅收藏夹"]),
    BottomNavItemSpec(name: "SUBSCRIPTIONS", label: "订阅", legacyAliases: ["订阅源", "RSS"]),
    BottomNavItemSpec(name: "LIVE", label: "直播", legacyAliases: []),
    BottomNavItemSpec(name: "WATCHLATER", label: "稍后看", legacyAliases: ["稍后再看"]),
    BottomNavItemSpec(name: "SETTINGS", label: "设置", legacyAliases: []),
    BottomNavItemSpec(name: "PLUGINS", label: "插件", legacyAliases: ["插件中心"]),
]

struct BottomBarLayoutPolicySpec: Equatable {
    let horizontalPadding: Float
    let rowPadding: Float
    let maxBarWidth: Float
}

struct Md3BottomBarFloatingChromeSpecSpec: Equatable {
    let cornerRadiusDp: Float
    let horizontalOutsidePaddingDp: Float
    let innerHorizontalPaddingDp: Float
    let itemSpacingDp: Float
    let shadowElevationDp: Float
    let showDivider: Bool
}

struct BiliPaiBottomBarSearchLayoutSpec: Equatable {
    let dockWidth: Float
    let searchWidth: Float
    let gap: Float
    let minimumIndicatorWidth: Float
    let indicatorReferenceWidth: Float
}

func resolveBottomNavItemLookupKeysSpec(item: BottomNavItemSpec, route: String, routeLower: String, routeUpper: String? = nil) -> Set<String> {
    var keys: Set<String> = [item.name, item.name.lowercased(), item.name.uppercased(), route, route.lowercased(), item.label, item.label.lowercased()]
    if let upper = routeUpper { keys.insert(upper) }
    for alias in item.legacyAliases { keys.insert(alias) }
    return keys
}

func resolveMd3BottomBarFloatingChromeSpecSpec(isFloating: Bool) -> Md3BottomBarFloatingChromeSpecSpec {
    if isFloating {
        return Md3BottomBarFloatingChromeSpecSpec(cornerRadiusDp: 50, horizontalOutsidePaddingDp: 36, innerHorizontalPaddingDp: 12, itemSpacingDp: 12, shadowElevationDp: 1, showDivider: false)
    }
    return Md3BottomBarFloatingChromeSpecSpec(cornerRadiusDp: 0, horizontalOutsidePaddingDp: 0, innerHorizontalPaddingDp: 0, itemSpacingDp: 0, shadowElevationDp: 0, showDivider: true)
}

func resolveMd3BottomBarDisplayModeSpec(normalizedLabelMode: Int) -> String {
    switch normalizedLabelMode {
    case 1: return "IconOnly"
    case 2: return "TextOnly"
    default: return "IconAndText"
    }
}

func shouldUseOfficialMd3FloatingToolbarSpec(isFloating: Bool, liquidGlassEnabled: Bool) -> Bool {
    isFloating && !liquidGlassEnabled
}

func shouldUseTransparentDockedBottomBarIndicatorSpec(hasUiSkinDecoration: Bool) -> Bool {
    hasUiSkinDecoration
}

func shouldUseTransparentFloatingContainerSpec(mode: String, hasUiSkinDecoration: Bool) -> Bool {
    mode == "None" && hasUiSkinDecoration
}

func resolveBiliPaiFloatingContainerModeSpec(usePlainMiuixFloatingBar: Bool, mode: String, hasUiSkinDecoration: Bool) -> String {
    if usePlainMiuixFloatingBar && !hasUiSkinDecoration { return "OPAQUE" }
    return shouldUseTransparentFloatingContainerSpec(mode: mode, hasUiSkinDecoration: hasUiSkinDecoration) ? "TRANSPARENT" : "DEFAULT"
}

func resolveBiliPaiFloatingBottomBarWidthSpec(containerWidth: Float, itemCount: Int, minEdgePadding: Float, contentPadding: Float, cornerRadius: Float, labelMode: Int, normalizedLabelMode: Int, tripleExtraLarge: Float, doubleExtraLarge: Float, extraLarge: Float, large: Float, extraSmall: Float, small: Float, minWidth: Float = BILIPAI_FLOATING_BOTTOM_BAR_MIN_WIDTH_DP) -> Float {
    let safeCount = max(itemCount, 1)
    let minimumItemWidth = max(cornerRadius, 0) * 2
    let contentPreferred: Float
    switch normalizedLabelMode {
    case 1: contentPreferred = minimumItemWidth
    case 2: contentPreferred = tripleExtraLarge + large + extraSmall
    default: contentPreferred = tripleExtraLarge + extraLarge + extraSmall
    }
    let preferredItemWidth = max(contentPreferred, minimumItemWidth)
    let preferredWidth = preferredItemWidth * Float(safeCount) + contentPadding * 2
    let minimumWidth = minimumItemWidth * Float(safeCount) + contentPadding * 2
    let widthCap = max(containerWidth - minEdgePadding * 2, minimumWidth)
    return min(max(min(preferredWidth, widthCap), minWidth), containerWidth)
}

func resolveBiliPaiBottomBarItemSlotWidthSpec(dockWidth: Float, horizontalPadding: Float, itemCount: Int) -> Float {
    let safeCount = max(itemCount, 1)
    return max((dockWidth - horizontalPadding * 2) / Float(safeCount), 0)
}

func resolveBiliPaiBottomBarItemCenterXSpec(itemIndex: Int, itemWidth: Float, horizontalPadding: Float) -> Float {
    let safeIndex = max(itemIndex, 0)
    return horizontalPadding + itemWidth * Float(safeIndex) + itemWidth / 2
}

func shouldExpandBiliPaiBottomBarSearchFieldSpec(searchExpanded: Bool, searchLayoutModeIsHomeAndSearch: Bool) -> Bool {
    searchExpanded && searchLayoutModeIsHomeAndSearch
}

func resolveBottomBarSearchExpansionOverrideOnSuggestionClickSpec(suggestionEnabled: Bool, isHomeItem: Bool, searchEnabled: Bool) -> Bool? {
    (suggestionEnabled && searchEnabled && isHomeItem) ? true : nil
}

func resolveBottomBarInlineSearchFieldExpandedSpec(layoutAwareExpanded: Bool, inlineSuggestionActive: Bool, effectiveExpanded: Bool) -> Bool {
    layoutAwareExpanded || (inlineSuggestionActive && effectiveExpanded)
}

func resolveBiliPaiBottomBarDockHeightSpec(searchExpanded: Bool, hasUiSkinDecoration: Bool, nativeMiuixNavigation: Bool, searchCircleSize: Float, skinDockHeight: Float) -> Float {
    if nativeMiuixNavigation && !hasUiSkinDecoration { return BILIPAI_BOTTOM_BAR_NATIVE_MIUIX_HEIGHT_DP }
    if hasUiSkinDecoration { return skinDockHeight }
    return searchCircleSize
}

func resolveBiliPaiBottomBarSearchHeightSpec(searchExpanded: Bool, minimumTouchTarget: Float, searchCircleSize: Float) -> Float {
    searchExpanded ? minimumTouchTarget : searchCircleSize
}

func resolveBottomBarRefractionCaptureWidthSpec(dockWidth: Float, launchAdjustedSearchGap: Float, searchWidth: Float, searchEnabled: Bool) -> Float {
    searchEnabled ? dockWidth + launchAdjustedSearchGap + searchWidth : dockWidth
}

func resolveBiliPaiBottomBarSearchLayoutSpec(containerWidth: Float, baseDockWidth: Float, itemSlotWidth: Float, minEdgePadding: Float, searchEnabled: Bool, searchExpanded: Bool, isCompactLayout: Bool, forceExpandedSearchWidth: Bool, gap: Float, searchCircleSize: Float, expandedSearchWidthCap: Float, expandedSearchWidthFloor: Float) -> BiliPaiBottomBarSearchLayoutSpec {
    if !searchEnabled {
        return BiliPaiBottomBarSearchLayoutSpec(dockWidth: baseDockWidth, searchWidth: 0, gap: 0, minimumIndicatorWidth: 0, indicatorReferenceWidth: itemSlotWidth)
    }
    let paddedAvailable = max(containerWidth - minEdgePadding * 2, 0)
    let fullAvailable = max(containerWidth, 0)
    let collapsedSearchWidth = searchCircleSize
    let compactHomeDockSize = searchCircleSize
    let expandedSearchWidth = min(expandedSearchWidthCap, max(paddedAvailable - compactHomeDockSize - gap, expandedSearchWidthFloor))
    let useExpandedSearchWidth = searchExpanded && (isCompactLayout || forceExpandedSearchWidth)
    let targetSearchWidth = useExpandedSearchWidth ? expandedSearchWidth : collapsedSearchWidth
    let targetDockWidth: Float
    if isCompactLayout && searchExpanded {
        targetDockWidth = min(compactHomeDockSize, max(paddedAvailable - targetSearchWidth - gap, 0))
    } else {
        targetDockWidth = min(baseDockWidth, max(fullAvailable - targetSearchWidth - gap, 0))
    }
    return BiliPaiBottomBarSearchLayoutSpec(dockWidth: targetDockWidth, searchWidth: targetSearchWidth, gap: gap, minimumIndicatorWidth: 0, indicatorReferenceWidth: itemSlotWidth)
}