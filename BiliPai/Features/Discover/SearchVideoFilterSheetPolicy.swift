import Foundation

/// 上游 search/SearchVideoFilterSheet.kt 的 Swift 对照：搜索结果筛选条与弹层（排序项由 resolveSearchVideoOrderOptions 提供；Miuix 非玻璃模式使用 Miuix 原生紧凑控件高，否则最小高 40dp；横向滚动内边距水平 12dp、Miuix 时额外顶部 ExtraSmall、底部 4dp；平板且宽屏时标签居中否则左起；每个排序项带 selected 语义与 Tag 容器形状；弹层提供排序/时长（SearchDuration）/日期区间日期选择器（rememberDatePickerState）/分区间隔与数量等筛选，日期用 SimpleDateFormat 本地化与 Calendar 时区换算；底部动作区确认/重置，使用 AppDialogAction；玻璃与液态 dock 自适应几何复用 BottomBarLiquidSegmentedControl）；附带 Miuix 非玻璃下的 AppExactTouchTargets 命中区域包装。
let VIDEO_FILTER_BAR_PADDING_H_DP: Float = 12
let VIDEO_FILTER_BAR_PADDING_BOTTOM_DP: Float = 4
let VIDEO_FILTER_BAR_MIN_HEIGHT_DP: Float = 40

func shouldUseMiuixCompactFilterControlSpec(miuixNonGlass: Bool) -> Bool {
    miuixNonGlass
}

func resolveVideoFilterBarTopPaddingSpec(miuixNonGlass: Bool, extraSmallDp: Float) -> Float {
    miuixNonGlass ? extraSmallDp : 0
}

func resolveVideoFilterBarMinHeightDpSpec(miuixNonGlass: Bool, miuixNativeHeightDp: Float) -> Float {
    miuixNonGlass ? miuixNativeHeightDp : VIDEO_FILTER_BAR_MIN_HEIGHT_DP
}

func resolveVideoFilterBarAlignmentSpec(isTabletDevice: Bool, isTablet: Bool) -> String {
    (isTabletDevice && isTablet) ? "center" : "start"
}

func shouldMarkVideoFilterOrderSelectedSpec(currentOrder: String, order: String) -> Bool {
    currentOrder == order
}

func resolveVideoFilterOrderOptionsSourceSpec() -> String {
    "resolveSearchVideoOrderOptions"
}

func shouldShowVideoFilterDatePickerSpec(kind: String) -> Bool {
    kind == "dateRange"
}

func resolveSearchDurationOptionKeysSpec() -> [String] {
    ["ALL", "UNDER_10_MIN", "10_TO_30_MIN", "30_TO_60_MIN", "OVER_60_MIN"]
}

func resolveSearchOrderOptionKeysSpec() -> [String] {
    ["TOTALRANK", "CLICK", "PUBDATE", "DM", "STOW"]
}

func shouldResetFilterSelectionsSpec(resetTapped: Bool) -> [String] {
    resetTapped ? ["order", "duration", "dateRange", "zone"] : []
}

func shouldApplyVideoFiltersOnConfirmSpec(changed: Bool) -> Bool {
    true
}

func resolveVideoFilterDockGeometryPolicySpec() -> String {
    "BottomBarLiquidSegmentedControl"
}

func shouldKeepSelectedFilterVisibleSpec() -> Bool {
    true
}

func resolveVideoFilterChipRoleSpec() -> String {
    "filterChip"
}

func shouldUseExactTouchTargetsSpec() -> Bool {
    true
}

func resolveVideoFilterDatePickerMinDateMsSpec(nowMs: Int64, daysBack: Int) -> Int64 {
    nowMs - Int64(daysBack) * 86_400_000
}

func resolveVideoFilterSheetSurfaceSpec() -> String {
    "AppModalBottomSheet"
}

func shouldShowVideoFilterActiveCountBadgeSpec(activeFilterCount: Int) -> Bool {
    activeFilterCount > 0
}

func resolveVideoFilterOrderFallbackKindSpec() -> String {
    "TOTALRANK"
}

func shouldPreserveFilterOnSheetDismissSpec() -> Bool {
    true
}