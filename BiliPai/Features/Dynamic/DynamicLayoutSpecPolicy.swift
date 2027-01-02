import Foundation

/// 上游 dynamic/DynamicLayoutPolicy.kt 的 Swift 对照：动态页布局（列表模式手动前置锚点、视频卡始终纵向、时间线 1840 上限 / 360 最小列宽 / 18 横 6 纵间距、用户横列 10/10、顶栏 14/20/50、侧栏 68/60、标签指示器外部有限值钳制回退选中项、卡片 12 内边距与 8 动作间距）。
enum DynamicVideoCardLayoutModeSpec: String, Equatable {
    case vertical = "VERTICAL"
    case horizontal = "HORIZONTAL"
}

let DYNAMIC_TIMELINE_MAX_WIDTH_DP: Float = 1840
let DYNAMIC_TIMELINE_MIN_COLUMN_WIDTH_DP: Float = 360
let DYNAMIC_TIMELINE_HORIZONTAL_SPACING_DP: Float = 18
let DYNAMIC_TIMELINE_VERTICAL_SPACING_DP: Float = 6
let DYNAMIC_HORIZONTAL_USER_LIST_PADDING_DP: Float = 10
let DYNAMIC_HORIZONTAL_USER_LIST_SPACING_DP: Float = 10
let DYNAMIC_TOP_BAR_PADDING_DP: Float = 14
let DYNAMIC_TOP_BAR_TAB_END_PADDING_DP: Float = 20
let DYNAMIC_TOP_BAR_HEIGHT_DP: Int = 50
let DYNAMIC_SIDEBAR_WIDTH_EXPANDED_DP: Float = 68
let DYNAMIC_SIDEBAR_WIDTH_COLLAPSED_DP: Float = 60
let DYNAMIC_CARD_OUTER_PADDING_DP: Float = 0
let DYNAMIC_CARD_CONTENT_PADDING_DP: Float = 12
let DYNAMIC_ACTION_BUTTON_SLOT_WEIGHT: Float = 1
let DYNAMIC_ACTION_BUTTON_SPACING_DP: Float = 8

func shouldUseDynamicManualPrependAnchorSpec(isListLayoutMode: Bool) -> Bool {
    isListLayoutMode
}

func resolveDynamicVideoCardLayoutModeSpec(containerWidthDp: Int) -> DynamicVideoCardLayoutModeSpec {
    .vertical
}

func resolveDynamicSidebarDividerTopOffsetSpec(topPadding: Float) -> Float {
    topPadding + Float(DYNAMIC_TOP_BAR_HEIGHT_DP)
}

func resolveDynamicTopBarTabHeightDpSpec(iconVisualSize: Float, fontScale: Float) -> Float {
    iconVisualSize * max(fontScale, 1)
}

func resolveDynamicTabIndicatorPositionSpec(selectedIndex: Int, externalPosition: Float?, itemCount: Int) -> Float {
    if itemCount <= 0 { return 0 }
    let lastIndex = itemCount - 1
    if let external = externalPosition, external.isFinite {
        return min(max(external, 0), Float(lastIndex))
    }
    return Float(min(max(selectedIndex, 0), lastIndex))
}

func resolveDynamicSidebarWidthSpec(isExpanded: Bool) -> Float {
    isExpanded ? DYNAMIC_SIDEBAR_WIDTH_EXPANDED_DP : DYNAMIC_SIDEBAR_WIDTH_COLLAPSED_DP
}

func shouldShowDynamicUserLiveBadgeSpec(isLive: Bool) -> Bool {
    isLive
}