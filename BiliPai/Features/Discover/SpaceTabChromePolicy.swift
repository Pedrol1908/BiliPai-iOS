import Foundation

/// 上游 space/SpaceTabChromePolicy.kt 的 Swift 对照：空间主 Tab/投稿 Tab/次级切换的段控样式、投稿工具栏自适应与拖动滚动增量。
struct SpaceSegmentedTabChromeSpec: Equatable {
    let selectedIndex: Int
    let heightDp: Int
    let indicatorHeightDp: Int
    let horizontalPaddingDp: Int
    let itemWidthDp: Int?
    let scrollable: Bool
    let liquidGlassEffectsEnabled: Bool
    let dragSelectionEnabled: Bool
}

struct SpaceContributionToolbarSpec: Equatable {
    let tabHeightDp: Int
    let tabIndicatorHeightDp: Int
    let collapsedTabWidthDp: Int
    let expandedTabRailHeightDp: Int
    let horizontalPaddingDp: Int
    let showVideoActions: Bool
    let showTotalText: Bool
    let showPlayAllText: Bool
    let showSortText: Bool
    let collapseAfterTabSelection: Bool
}

let SPACE_SEGMENTED_TAB_HORIZONTAL_PADDING_DP = 16
let SPACE_SCROLLABLE_CONTRIBUTION_ITEM_MIN_WIDTH_DP = 104
let SPACE_SCROLLABLE_CONTRIBUTION_ITEM_MAX_WIDTH_DP = 320
let SPACE_SCROLLABLE_CONTRIBUTION_ITEM_EMERGENCY_MIN_WIDTH_DP = 72
let SPACE_SECONDARY_MIN_VISIBLE_ITEM_COUNT = 3
let SPACE_SCROLLABLE_CONTRIBUTION_ITEM_TEXT_PADDING_DP = 44
let SPACE_SCROLLABLE_CONTRIBUTION_CJK_CHAR_WIDTH_DP = 15
let SPACE_SCROLLABLE_CONTRIBUTION_ASCII_CHAR_WIDTH_DP = 8
let SPACE_CONTRIBUTION_TOOLBAR_COMPACT_WIDTH_DP = 430
let SPACE_CONTRIBUTION_TOOLBAR_ROOMY_WIDTH_DP = 480
let SPACE_SEGMENTED_CONTROL_HEIGHT_DP = 40
let SPACE_SEGMENTED_INDICATOR_HEIGHT_DP = 30
let SPACE_COMPACT_CONTROL_HEIGHT_DP = 40
let SPACE_MINIMUM_TOUCH_TARGET_DP = 48

/// 与圆角液态指示条高度匹配：按控件高度的 75% 取整。
func roundMatchedSpaceLiquidIndicatorHeightDp(_ controlHeightDp: Float) -> Int {
    max(Int((controlHeightDp * 0.75).rounded()), 1)
}

struct SpaceMainTabInput: Equatable {
    let id: String
    let title: String
    init(id: String, title: String = "") { self.id = id; self.title = title }
}

struct SpaceContributionTabInput: Equatable {
    let id: String
    let subTabId: String
    let title: String
    init(id: String, subTabId: String = "", title: String = "") { self.id = id; self.subTabId = subTabId; self.title = title }
}

struct SpaceSecondarySwitchItemInput: Equatable {
    let id: String
    let title: String
    init(id: String, title: String = "") { self.id = id; self.title = title }
}

enum SpaceVideoSortOrder: String, Equatable {
    case pubdate, oldestPubdate, click, stow
}

func resolveSpaceMainTabChromeSpec(tabs: [SpaceMainTabInput], selectedTabId: String) -> SpaceSegmentedTabChromeSpec {
    let selectedIndex = tabs.firstIndex { $0.id == selectedTabId } ?? 0
    return SpaceSegmentedTabChromeSpec(
        selectedIndex: selectedIndex,
        heightDp: SPACE_SEGMENTED_CONTROL_HEIGHT_DP,
        indicatorHeightDp: SPACE_SEGMENTED_INDICATOR_HEIGHT_DP,
        horizontalPaddingDp: SPACE_SEGMENTED_TAB_HORIZONTAL_PADDING_DP,
        itemWidthDp: nil,
        scrollable: tabs.count > 4,
        liquidGlassEffectsEnabled: true,
        dragSelectionEnabled: tabs.count > 1
    )
}

func resolveSpaceContributionTabChromeSpec(tabs: [SpaceContributionTabInput], selectedTabId: String, selectedSubTabId: String) -> SpaceSegmentedTabChromeSpec {
    let selectedIndex = tabs.firstIndex { $0.id == selectedTabId } ?? tabs.firstIndex { $0.subTabId == selectedSubTabId } ?? 0
    return SpaceSegmentedTabChromeSpec(
        selectedIndex: selectedIndex,
        heightDp: SPACE_COMPACT_CONTROL_HEIGHT_DP,
        indicatorHeightDp: roundMatchedSpaceLiquidIndicatorHeightDp(Float(SPACE_COMPACT_CONTROL_HEIGHT_DP)),
        horizontalPaddingDp: SPACE_SEGMENTED_TAB_HORIZONTAL_PADDING_DP,
        itemWidthDp: resolveSpaceContributionTabItemWidthDp(titles: tabs.map { $0.title }),
        scrollable: shouldScrollSpaceContributionTabs(tabs.count),
        liquidGlassEffectsEnabled: false,
        dragSelectionEnabled: false
    )
}

func resolveSpaceSecondarySwitchChromeSpec(items: [SpaceSecondarySwitchItemInput], selectedId: String) -> SpaceSegmentedTabChromeSpec {
    SpaceSegmentedTabChromeSpec(
        selectedIndex: items.firstIndex { $0.id == selectedId } ?? 0,
        heightDp: SPACE_MINIMUM_TOUCH_TARGET_DP,
        indicatorHeightDp: SPACE_SEGMENTED_INDICATOR_HEIGHT_DP,
        horizontalPaddingDp: SPACE_SEGMENTED_TAB_HORIZONTAL_PADDING_DP,
        itemWidthDp: nil,
        scrollable: !items.isEmpty,
        liquidGlassEffectsEnabled: false,
        dragSelectionEnabled: false
    )
}

func resolveSpaceContributionToolbarSpec(widthDp: Int, selectedSubTabId: String, tabCount: Int, selectedTitle: String = "") -> SpaceContributionToolbarSpec {
    let showVideoActions = selectedSubTabId == "VIDEO" || selectedSubTabId == "CHARGING_VIDEO"
    let compactActions = widthDp < SPACE_CONTRIBUTION_TOOLBAR_COMPACT_WIDTH_DP || tabCount > 2
    let roomy = widthDp >= SPACE_CONTRIBUTION_TOOLBAR_ROOMY_WIDTH_DP && tabCount <= 2
    return SpaceContributionToolbarSpec(
        tabHeightDp: 40,
        tabIndicatorHeightDp: roundMatchedSpaceLiquidIndicatorHeightDp(40),
        collapsedTabWidthDp: resolveSpaceContributionCollapsedTabWidthDp(title: selectedTitle, widthDp: widthDp),
        expandedTabRailHeightDp: 40,
        horizontalPaddingDp: 12,
        showVideoActions: showVideoActions,
        showTotalText: showVideoActions && roomy,
        showPlayAllText: showVideoActions && !compactActions,
        showSortText: showVideoActions && !compactActions,
        collapseAfterTabSelection: false
    )
}

func resolveSpaceContributionCollapsedTabWidthDp(title: String, widthDp: Int) -> Int {
    let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
    let minimumWidth = normalizedTitle.count <= 2 ? 88 : 104
    let maximumWidth = min(156, max(Int((Double(widthDp) * 0.45).rounded()), minimumWidth))
    let containsWideText = normalizedTitle.unicodeScalars.contains { $0.value > 127 }
    let estimatedWidth = containsWideText ? estimateSpaceContributionTabTitleWidthDp(normalizedTitle) : minimumWidth
    return min(max(estimatedWidth, minimumWidth), maximumWidth)
}

func resolveSpaceVideoSortCompactLabel(order: SpaceVideoSortOrder) -> String {
    switch order {
    case .pubdate: return "最新"
    case .oldestPubdate: return "最早"
    case .click: return "播放"
    case .stow: return "收藏"
    }
}

func shouldScrollSpaceContributionTabs(_ tabCount: Int) -> Bool { tabCount > 3 }

func estimateSpaceContributionTabTitleWidthDp(_ title: String) -> Int {
    var textWidth = 0
    for scalar in title.unicodeScalars {
        textWidth += scalar.value <= 127 ? SPACE_SCROLLABLE_CONTRIBUTION_ASCII_CHAR_WIDTH_DP : SPACE_SCROLLABLE_CONTRIBUTION_CJK_CHAR_WIDTH_DP
    }
    return textWidth + SPACE_SCROLLABLE_CONTRIBUTION_ITEM_TEXT_PADDING_DP
}

func resolveSpaceContributionTabItemWidthDp(titles: [String]) -> Int {
    let widestTitle = titles.map { estimateSpaceContributionTabTitleWidthDp($0) }.max() ?? 0
    return min(max(widestTitle, SPACE_SCROLLABLE_CONTRIBUTION_ITEM_MIN_WIDTH_DP), SPACE_SCROLLABLE_CONTRIBUTION_ITEM_MAX_WIDTH_DP)
}

func shouldScrollSpaceSecondarySwitch(itemCount: Int, itemWidthDp: Int, viewportWidthDp: Int, containerHorizontalPaddingDp: Int) -> Bool {
    let contentWidthDp = itemCount * itemWidthDp + containerHorizontalPaddingDp * 2
    return contentWidthDp > viewportWidthDp
}

func resolveSpaceSecondarySwitchNonGlassMinTabWidthDp() -> Int { SPACE_MINIMUM_TOUCH_TARGET_DP }

func shouldScrollSpaceSecondarySwitchForNonGlass(itemCount: Int) -> Bool { itemCount > 0 }

func resolveSpaceSecondarySwitchAdaptiveItemWidthDp(preferredItemWidthDp: Int, itemCount: Int, viewportWidthDp: Int, containerHorizontalPaddingDp: Int) -> Int {
    if itemCount <= 0 || viewportWidthDp <= 0 { return preferredItemWidthDp }
    let visibleItemCount = min(itemCount, SPACE_SECONDARY_MIN_VISIBLE_ITEM_COUNT)
    let availableWidthDp = max(viewportWidthDp - containerHorizontalPaddingDp * 2, 0)
    let widthForVisibleItemsDp = availableWidthDp / visibleItemCount
    return max(min(preferredItemWidthDp, widthForVisibleItemsDp), SPACE_SCROLLABLE_CONTRIBUTION_ITEM_EMERGENCY_MIN_WIDTH_DP)
}

func resolveSpaceSecondarySwitchDragScrollDeltaPx(indicatorPosition: Float, itemWidthPx: Float, viewportWidthPx: Float, currentScrollPx: Float, containerHorizontalPaddingPx: Float, edgePaddingPx: Float) -> Float {
    if itemWidthPx <= 0 || viewportWidthPx <= 0 { return 0 }
    let indicatorLeftPx = containerHorizontalPaddingPx + indicatorPosition * itemWidthPx - currentScrollPx
    let indicatorRightPx = indicatorLeftPx + itemWidthPx
    if indicatorLeftPx < edgePaddingPx { return indicatorLeftPx - edgePaddingPx }
    if indicatorRightPx > viewportWidthPx - edgePaddingPx { return indicatorRightPx - (viewportWidthPx - edgePaddingPx) }
    return 0
}