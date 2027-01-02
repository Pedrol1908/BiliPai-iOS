import Foundation

/// 上游 home/components/TopBar.kt 的 Swift 对照：首页顶栏（16/14dp 指示器内边距、600dp 宽屏中心阈值、1.5s settle、标签模式归一 0/1/2、Dock/指示器宽高与 2/4/1/0.5/4dp 间隙、弹性与换行宽度、可见槽位与 MD3/iOS 宽度计算）。
let IOS_TOP_TAB_CONTENT_PADDING_DP: Float = 2
let TOP_TAB_WIDE_CENTER_BREAKPOINT_DP: Float = 600
let TOP_TAB_INDICATOR_SETTLE_TIMEOUT_MILLIS: Int64 = 1500
let TOP_TAB_INDICATOR_CONTENT_PADDING_DP: Float = 14

func normalizeTopTabLabelModeSpec(_ mode: Int) -> Int {
    if mode == 0 || mode == 1 || mode == 2 { return mode }
    return 2
}

func shouldShowTopTabIconSpec(mode: Int) -> Bool {
    let normalized = normalizeTopTabLabelModeSpec(mode)
    return normalized == 0 || normalized == 1
}

func shouldShowTopTabTextSpec(mode: Int) -> Bool {
    let normalized = normalizeTopTabLabelModeSpec(mode)
    return normalized == 0 || normalized == 2
}

func resolveFloatingIndicatorStartPaddingPxSpec(baseInsetPx: Float, leftBiasPx: Float) -> Float {
    max(baseInsetPx - leftBiasPx, 0)
}

func resolveTopTabRowHorizontalPaddingDpSpec(isFloatingStyle: Bool, edgeToEdge: Bool = false, labelMode: Int = 0) -> Float {
    if edgeToEdge { return 0 }
    if isFloatingStyle { return 0 }
    return normalizeTopTabLabelModeSpec(labelMode) == 2 ? 0 : 4
}

func resolveTopTabDockIndicatorHorizontalGapDpSpec(hasOuterChromeSurface: Bool, isLiquidGlassReuseEnabled: Bool = false) -> Float {
    isLiquidGlassReuseEnabled ? 4 : 2
}

func resolveTopTabDockIndicatorVerticalGapDpSpec(hasOuterChromeSurface: Bool, isLiquidGlassReuseEnabled: Bool = false) -> Float {
    let standardGap: Float = 1
    return isLiquidGlassReuseEnabled ? max(standardGap - 0.5, 0.5) : standardGap
}

func resolveTopTabDockEndInsetDpSpec(wrapContent: Bool, isFloatingStyle: Bool) -> Float {
    (wrapContent || isFloatingStyle) ? 4 : 0
}

func resolveMd3TopTabUnderlineCenterOffsetDpSpec(showIcon: Bool, showText: Bool) -> Float {
    if showIcon && showText { return 26 }
    if showIcon { return 13 }
    return 14
}

func resolveTopTabDockIndicatorWidthDpSpec(itemWidthDp: Float, horizontalGapDp: Float, minWidthDp: Float = 0) -> Float {
    if itemWidthDp <= 0 { return 0 }
    let maxWidth = max(itemWidthDp - max(horizontalGapDp, 0) * 2, 0)
    let minWidth = min(max(minWidthDp, 0), itemWidthDp)
    return max(maxWidth, minWidth)
}

func resolveTopTabInterpolatedIndicatorWidthDpSpec(position: Float, itemWidthDp: Float, horizontalGapDp: Float, contentWidthsDp: [Float]) -> Float {
    if itemWidthDp <= 0 { return 0 }
    let slotMax = resolveTopTabDockIndicatorWidthDpSpec(itemWidthDp: itemWidthDp, horizontalGapDp: horizontalGapDp)
    if contentWidthsDp.isEmpty { return slotMax }
    let clamped = min(max(position, 0), Float(contentWidthsDp.count - 1))
    let start = Int(clamped)
    let end = min(start + 1, contentWidthsDp.count - 1)
    let fraction = clamped - Float(start)
    let interpolated = contentWidthsDp[start] + (contentWidthsDp[end] - contentWidthsDp[start]) * fraction
    let contentWidth = interpolated + TOP_TAB_INDICATOR_CONTENT_PADDING_DP * 2 + horizontalGapDp * 2
    return min(max(contentWidth, horizontalGapDp * 2 + 1), slotMax)
}

func resolveTopTabDockIndicatorHeightDpSpec(rowHeightDp: Float, verticalGapDp: Float, minHeightDp: Float, resolvedSegmentHeightDp: Float) -> Float {
    if rowHeightDp <= 0 { return 0 }
    let maxHeight = max(rowHeightDp - max(verticalGapDp, 0) * 2, 0)
    let minHeight = min(max(minHeightDp, 0), rowHeightDp)
    return max(min(resolvedSegmentHeightDp, maxHeight), minHeight)
}

func resolveMd3TopTabMinItemWidthDpSpec(labelMode: Int) -> Float {
    switch normalizeTopTabLabelModeSpec(labelMode) {
    case 0: return 80
    case 1: return 48
    default: return 64
    }
}

func resolveMd3TopTabMaxItemWidthDpSpec(labelMode: Int) -> Float {
    switch normalizeTopTabLabelModeSpec(labelMode) {
    case 0: return 96
    case 1: return 64
    default: return 88
    }
}

func resolveWideTopTabMinimumWidthDpSpec(labelMode: Int, fontScale: Float) -> Float {
    let minWidth = resolveMd3TopTabMinItemWidthDpSpec(labelMode: labelMode)
    return shouldShowTopTabTextSpec(mode: labelMode) ? minWidth * max(fontScale, 1) : minWidth
}

func resolveTopTabWrapItemWidthDpSpec(labelMode: Int, isFloatingStyle: Bool = true) -> Float {
    let floor = resolveMd3TopTabMinItemWidthDpSpec(labelMode: labelMode)
    let preferred: Float
    switch normalizeTopTabLabelModeSpec(labelMode) {
    case 0: preferred = isFloatingStyle ? 84 : 80
    case 1: preferred = isFloatingStyle ? 56 : 52
    default: preferred = isFloatingStyle ? 72 : 68
    }
    return max(preferred, floor)
}

func shouldWrapTopTabDockWidthSpec(isFloatingStyle: Bool, hasOuterChromeSurface: Bool, edgeToEdge: Bool) -> Bool {
    if edgeToEdge { return false }
    return isFloatingStyle || hasOuterChromeSurface
}

func resolveTopTabDockWrapWidthDpSpec(itemWidthDp: Float, categoryCount: Int, maxWidthDp: Float, contentPaddingHorizontalDp: Float = 0) -> Float {
    if itemWidthDp <= 0 || categoryCount <= 0 { return 0 }
    let content = itemWidthDp * Float(categoryCount) + max(contentPaddingHorizontalDp, 0) * 2
    if maxWidthDp <= 0 { return content }
    return min(max(content, 0), maxWidthDp)
}

func resolveTopTabDockItemWidthDpSpec(maxWidthDp: Float, categoryCount: Int, labelMode: Int, isFloatingStyle: Bool, wrapContent: Bool, fillItemWidthDp: Float) -> Float {
    if !wrapContent || categoryCount <= 0 { return fillItemWidthDp }
    let preferred = resolveTopTabWrapItemWidthDpSpec(labelMode: labelMode, isFloatingStyle: isFloatingStyle)
    let endInset = resolveTopTabDockEndInsetDpSpec(wrapContent: true, isFloatingStyle: isFloatingStyle)
    let wrapWidth = resolveTopTabDockWrapWidthDpSpec(itemWidthDp: preferred, categoryCount: categoryCount, maxWidthDp: maxWidthDp, contentPaddingHorizontalDp: endInset)
    if wrapWidth <= maxWidthDp + 0.01 && preferred * Float(categoryCount) + endInset * 2 <= maxWidthDp + 0.01 {
        return preferred
    }
    return fillItemWidthDp
}

func resolveTopTabDockIndicatorOffsetPxSpec(slotTranslationPx: Float, horizontalGapPx: Float) -> Float {
    slotTranslationPx + max(horizontalGapPx, 0)
}

func resolveTopTabEdgeAwarePanelOffsetPxSpec(position: Float, lastIndex: Int, panelOffsetPx: Float) -> Float {
    if lastIndex <= 0 || panelOffsetPx == 0 { return 0 }
    let clamped = min(max(position, 0), Float(lastIndex))
    let outwardDistance = panelOffsetPx > 0 ? Float(lastIndex) - clamped : clamped
    let edgeFactor = min(max(outwardDistance / 0.25, 0), 1)
    return panelOffsetPx * edgeFactor
}

func resolveTopTabVisibleSlotsSpec(categoryCount: Int, longestLabelLength: Int = 0) -> Int {
    let capped = min(categoryCount, COMPACT_HOME_TOP_TAB_LIMIT)
    if capped >= 1 && capped <= 3 { return capped }
    if capped <= 4 { return 4 }
    return longestLabelLength >= 8 ? 4 : 5
}

func resolveMd3TopTabVisibleSlotsSpec() -> Int { 3 }

func resolveMd3TopTabLayoutVisibleSlotsSpec(categoryCount: Int, labelMode: Int, showPartitionAction: Bool, fontScale: Float = 1, containerWidthDp: Float = 0, slotLimit: Int = COMPACT_HOME_TOP_TAB_LIMIT) -> Int {
    let minWidth = resolveMd3TopTabMinItemWidthDpSpec(labelMode: labelMode)
    if slotLimit > COMPACT_HOME_TOP_TAB_LIMIT && containerWidthDp > 0 {
        let scaledMinWidth = resolveWideTopTabMinimumWidthDpSpec(labelMode: labelMode, fontScale: fontScale)
        let maxFit = max(Int(containerWidthDp / scaledMinWidth), 1)
        return max(min(categoryCount, min(slotLimit, maxFit)), 1)
    }
    let normalized = normalizeTopTabLabelModeSpec(labelMode)
    let hasSupported = normalized >= 0 && normalized <= 2
    let capped = min(categoryCount, COMPACT_HOME_TOP_TAB_LIMIT)
    var baseSlots: Int
    if !showPartitionAction && hasSupported && capped >= 4 {
        baseSlots = fontScale > 1.15 ? min(capped, 4) : capped
    } else {
        baseSlots = resolveMd3TopTabVisibleSlotsSpec()
    }
    if containerWidthDp <= 0 { return baseSlots }
    let maxFit = max(Int(containerWidthDp / minWidth), 1)
    return min(baseSlots, maxFit)
}

func resolveIosTopTabLayoutVisibleSlotsSpec(categoryCount: Int, labelMode: Int, containerWidthDp: Float = 0, fontScale: Float = 1, slotLimit: Int = COMPACT_HOME_TOP_TAB_LIMIT) -> Int {
    resolveMd3TopTabLayoutVisibleSlotsSpec(categoryCount: categoryCount, labelMode: labelMode, showPartitionAction: false, fontScale: slotLimit > COMPACT_HOME_TOP_TAB_LIMIT ? fontScale : 1, containerWidthDp: containerWidthDp, slotLimit: slotLimit)
}

func resolveMd3TopTabItemWidthDpSpec(containerWidthDp: Float, visibleSlots: Int = resolveMd3TopTabVisibleSlotsSpec(), labelMode: Int = 2) -> Float {
    if containerWidthDp <= 0 { return 96 }
    let minWidth = resolveMd3TopTabMinItemWidthDpSpec(labelMode: labelMode)
    let maxWidth = resolveMd3TopTabMaxItemWidthDpSpec(labelMode: labelMode)
    if visibleSlots >= 5 {
        return min(max(containerWidthDp / Float(visibleSlots), minWidth), maxWidth)
    }
    return max(containerWidthDp / Float(max(visibleSlots, 1)), max(minWidth, 88))
}

func resolveIosTopTabItemWidthDpSpec(containerWidthDp: Float, categoryCount: Int, labelMode: Int, fontScale: Float = 1, slotLimit: Int = COMPACT_HOME_TOP_TAB_LIMIT) -> Float {
    let usableWidth = max(containerWidthDp - IOS_TOP_TAB_CONTENT_PADDING_DP * 2, 0)
    let visibleSlots = resolveIosTopTabLayoutVisibleSlotsSpec(categoryCount: categoryCount, labelMode: labelMode, containerWidthDp: usableWidth, fontScale: fontScale, slotLimit: slotLimit)
    return resolveMd3TopTabItemWidthDpSpec(containerWidthDp: usableWidth, visibleSlots: visibleSlots, labelMode: labelMode)
}

func resolveFixedHomeTopTabItemWidthDpSpec(containerWidthDp: Float, categoryCount: Int) -> Float {
    if containerWidthDp <= 0 || categoryCount <= 0 { return 0 }
    return containerWidthDp / Float(categoryCount)
}

func resolveMd3TopTabContentPaddingDpSpec(containerWidthDp: Float, itemWidthDp: Float, categoryCount: Int, labelMode: Int = 0) -> Float {
    if containerWidthDp <= 0 || itemWidthDp <= 0 || categoryCount <= 0 { return 0 }
    let contentWidth = itemWidthDp * Float(categoryCount)
    let leftover = max(containerWidthDp - contentWidth, 0)
    if containerWidthDp >= TOP_TAB_WIDE_CENTER_BREAKPOINT_DP || categoryCount < 3 { return leftover / 2 }
    return 0
}

func resolveMd3VisibleTabIndicesSpec(totalCount: Int, selectedIndex: Int, visibleSlots: Int = resolveMd3TopTabVisibleSlotsSpec()) -> [Int] {
    if totalCount <= 0 { return [] }
    return Array(0..<totalCount)
}

func resolveMd3SelectedVisibleIndexSpec(visibleIndices: [Int], selectedIndex: Int) -> Int {
    if let idx = visibleIndices.firstIndex(of: selectedIndex) { return idx }
    return 0
}

func resolveTopTabMinItemWidthDpSpec(isFloatingStyle: Bool) -> Float {
    isFloatingStyle ? 72 : 64
}

func resolveTopTabItemWidthDpSpec(containerWidthDp: Float, categoryCount: Int, isFloatingStyle: Bool, longestLabelLength: Int = 0) -> Float {
    if containerWidthDp <= 0 { return resolveTopTabMinItemWidthDpSpec(isFloatingStyle: isFloatingStyle) }
    let slots = max(resolveTopTabVisibleSlotsSpec(categoryCount: categoryCount, longestLabelLength: longestLabelLength), 1)
    return max(containerWidthDp / Float(slots), resolveTopTabMinItemWidthDpSpec(isFloatingStyle: isFloatingStyle))
}

func resolveTopTabVisibleCategorySlotsSpec(categoryCount: Int, longestLabelLength: Int = 0) -> Int {
    min(max(resolveTopTabVisibleSlotsSpec(categoryCount: categoryCount, longestLabelLength: longestLabelLength), 1), max(categoryCount, 1))
}

func resolveTopTabActionSlotWidthDpSpec(containerWidthDp: Float, categoryCount: Int, longestLabelLength: Int = 0) -> Float {
    if containerWidthDp <= 0 { return 0 }
    let categorySlots = resolveTopTabVisibleCategorySlotsSpec(categoryCount: categoryCount, longestLabelLength: longestLabelLength)
    return containerWidthDp / Float(categorySlots + 1)
}

func resolveMd3TopTabLabelModeSpec(requestedLabelMode: Int) -> Int {
    normalizeTopTabLabelModeSpec(requestedLabelMode)
}

func resolveTopTabIconFamilySpec(chromeIconFamily: String, iconStyle: String = "AUTO") -> String {
    if iconStyle == "MD3_STANDARD" { return "MATERIAL" }
    return chromeIconFamily
}

func resolveMd3TopTabRowVariantSpec() -> String { "UNDERLINE_FIXED" }

func resolveTopTabCategoryIconNameSpec(categoryKey: String, selected: Bool) -> String {
    let normalized = categoryKey.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if normalized == "SUBSCRIPTIONS" { return "rss_feed" }
    switch normalized {
    case "RECOMMEND": return "home"
    case "FOLLOW": return "person"
    case "POPULAR": return "trending_up"
    case "LIVE": return "live_tv"
    case "ANIME": return "collections_bookmark"
    case "GAME": return "sports_esports"
    case "KNOWLEDGE": return "lightbulb"
    case "TECH": return "smart_toy"
    default: return "menu_open"
    }
}