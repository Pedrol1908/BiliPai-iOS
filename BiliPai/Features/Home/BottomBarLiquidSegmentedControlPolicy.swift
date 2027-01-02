import Foundation

/// 上游 home/components/BottomBarLiquidSegmentedControl.kt 的 Swift 对照：底栏液态分段控件（58dp 高、指示器高宽比 1.6..3.2 与 4dp 内缩、禁用文字 0.42 透明度、>=2 项占满槽位与拖动/扫过/位置钳制）。
let BOTTOM_BAR_LIQUID_SEGMENTED_CONTROL_HEIGHT_DP: Float = 58
let SEGMENTED_CONTROL_MIN_INDICATOR_ASPECT_RATIO: Float = 1.6
let SEGMENTED_CONTROL_MAX_INDICATOR_ASPECT_RATIO: Float = 3.2
let SEGMENTED_CONTROL_INDICATOR_HORIZONTAL_INSET_DP: Float = 4

func resolveSegmentedControlLiquidGlassEnabledSpec(liquidGlassEffectsEnabled: Bool, sdkInt: Int, androidNativeLiquidGlassEnabled: Bool) -> Bool {
    if !liquidGlassEffectsEnabled || sdkInt < 31 { return false }
    return androidNativeLiquidGlassEnabled
}

func resolveLiquidSegmentedControlUnselectedTextAlphaSpec(enabled: Bool) -> Float { enabled ? 1 : 0.42 }

func resolveSegmentedControlIndicatorWidthDpSpec(slotWidthDp: Float, indicatorHeightDp: Float, itemCount: Int) -> Float {
    if slotWidthDp <= 0 || indicatorHeightDp <= 0 || itemCount <= 0 { return 0 }
    let insetWidth = max(slotWidthDp - SEGMENTED_CONTROL_INDICATOR_HORIZONTAL_INSET_DP * 2, 0)
    if itemCount >= 2 { return slotWidthDp }
    return min(insetWidth, indicatorHeightDp * SEGMENTED_CONTROL_MAX_INDICATOR_ASPECT_RATIO)
}

func resolveSegmentedControlIndicatorHeightDpSpec(slotWidthDp: Float, indicatorHeightDp: Float) -> Float {
    if slotWidthDp <= 0 || indicatorHeightDp <= 0 { return 0 }
    return min(indicatorHeightDp, slotWidthDp / SEGMENTED_CONTROL_MIN_INDICATOR_ASPECT_RATIO)
}

func resolveSegmentedControlIndicatorOffsetDpSpec(position: Float, slotWidthDp: Float, contentPaddingDp: Float) -> Float {
    contentPaddingDp + slotWidthDp * position
}

func shouldFollowSegmentedControlIndicatorDragSpec(pointerX: Float, indicatorPosition: Float, itemWidthPx: Float) -> Bool {
    if itemWidthPx <= 0 { return false }
    let startX = indicatorPosition * itemWidthPx
    return pointerX >= startX && pointerX <= startX + itemWidthPx
}

func resolveSegmentedControlSweepSelectionIndexSpec(pointerX: Float, itemWidthPx: Float, itemCount: Int) -> Int {
    if itemWidthPx <= 0 || itemCount <= 0 { return 0 }
    return min(max(Int(max(pointerX, 0) / itemWidthPx), 0), itemCount - 1)
}

func resolveSegmentedControlIndicatorPositionSpec(internalPosition: Float, externalPosition: Float?, itemCount: Int) -> Float {
    if itemCount <= 0 { return 0 }
    return min(max(externalPosition ?? internalPosition, 0), Float(itemCount - 1))
}