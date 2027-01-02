import Foundation

/// 上游 home/components/FloatingBottomBar.kt 的 Swift 对照：悬浮底栏（0.6 弹性增益/0.025 最大拉伸/360dp 边缘滚动/56dp 壳与指示器、0.05 外部 Pager 吸附容差、拖动所有权与跟随抑制、指示器动画/按压/可见位置判定）。
let DOCK_SHELL_ELASTIC_GAIN: Float = 0.6
let DOCK_DRAG_EDGE_SCROLL_SPEED_DP: Float = 360
let DOCK_SHELL_MAX_EXTRA_STRETCH: Float = 0.025
let FLOATING_BOTTOM_BAR_INDICATOR_HEIGHT_DP: Float = 56
let FLOATING_BOTTOM_BAR_DEFAULT_SHELL_HEIGHT_DP: Float = 56
let EXTERNAL_PAGER_INDICATOR_CATCH_UP_EPSILON: Float = 0.05

enum FloatingBottomBarModeSpec: String, Equatable {
    case liquidGlass
    case blur
    case none
}

func resolveDockDragTranslationPxSpec(crossAxisExtentPx: Float, dragPx: Float) -> Float {
    let extent = max(crossAxisExtentPx, 1)
    return extent * tanh(0.05 * dragPx / extent) * DOCK_SHELL_ELASTIC_GAIN
}

func resolveIndicatorOwnedTargetOnDragStopSpec(targetIndex: Int, selectedIndex: Int, hasExternalPagerPosition: Bool, indicatorPosition: Float? = nil) -> Int? {
    if !hasExternalPagerPosition { return nil }
    let pos = indicatorPosition ?? Float(targetIndex)
    if targetIndex == selectedIndex && abs(pos - Float(targetIndex)) <= 0.001 { return nil }
    return targetIndex
}

func isExternalPagerCaughtUpToOwnedTargetSpec(ownedTargetIndex: Int?, externalPosition: Float?, catchUpEpsilon: Float = EXTERNAL_PAGER_INDICATOR_CATCH_UP_EPSILON) -> Bool {
    guard let owned = ownedTargetIndex, let external = externalPosition else { return false }
    return abs(external - Float(owned)) <= catchUpEpsilon
}

func shouldSuppressExternalPagerIndicatorFollowSpec(ownedTargetIndex: Int?, previousExternalPosition: Float?, externalPosition: Float?, isPagerScrolling: Bool, catchUpEpsilon: Float = EXTERNAL_PAGER_INDICATOR_CATCH_UP_EPSILON, internalPosition: Float? = nil) -> Bool {
    guard let owned = ownedTargetIndex else { return false }
    let target = Float(owned)
    if let prev = previousExternalPosition, let ext = externalPosition, abs(ext - target) > abs(prev - target) + 0.0001 {
        return false
    }
    if isPagerScrolling { return true }
    if externalPosition == nil { return true }
    if let internalPos = internalPosition, abs(internalPos - target) > 0.001 { return true }
    return !isExternalPagerCaughtUpToOwnedTargetSpec(ownedTargetIndex: owned, externalPosition: externalPosition, catchUpEpsilon: catchUpEpsilon)
}

func shouldAnimateIndicatorToSelectedIndexSpec(isDragging: Bool, isPagerScrolling: Bool, indicatorTarget: Float, selectedIndex: Int, ownedTargetIndex: Int?, hasExternalPagerFollow: Bool = false, pendingDragSelectionOrigin: Int? = nil) -> Bool {
    if isDragging || isPagerScrolling { return false }
    if selectedIndex == pendingDragSelectionOrigin { return false }
    if hasExternalPagerFollow && ownedTargetIndex == nil { return false }
    if abs(indicatorTarget - Float(selectedIndex)) <= 0.001 { return false }
    if let owned = ownedTargetIndex, owned != selectedIndex { return false }
    return true
}

func resolveFloatingDockWobbleManualInteractionSpec(indicatorDragging: Bool, pagerDragging: Bool?, pagerScrolling: Bool, tapMotionActive: Bool, indicatorOwnsTarget: Bool) -> Bool {
    indicatorDragging || (pagerDragging ?? (pagerScrolling && !tapMotionActive && !indicatorOwnsTarget))
}

func shouldStartExternalPagerIndicatorPressSpec(effectsEnabled: Bool, isPagerScrolling: Bool, externalPosition: Float?) -> Bool {
    guard effectsEnabled, isPagerScrolling, let pos = externalPosition, pos.isFinite else { return false }
    return abs(pos - Float(pos.rounded())) > 0.001
}

func resolveFloatingDockVisualIndicatorPositionSpec(internalPosition: Float, externalPosition: Float?, maxTabIndex: Int, externalPagerMotionEffectsEnabled: Bool, isDragging: Bool, ownedTargetIndex: Int?, isPagerScrolling: Bool = false) -> Float {
    if externalPagerMotionEffectsEnabled && !isDragging && ownedTargetIndex == nil, let ext = externalPosition {
        return min(max(ext, 0), Float(max(maxTabIndex, 0)))
    }
    return internalPosition
}

func shouldStartFloatingDockPagerSelectionFeedbackSpec(targetIndex: Int, tapTargetIndex: Int?, dragOwnedTargetIndex: Int?, isDragging: Bool) -> Bool {
    !isDragging && targetIndex != tapTargetIndex && targetIndex != dragOwnedTargetIndex
}