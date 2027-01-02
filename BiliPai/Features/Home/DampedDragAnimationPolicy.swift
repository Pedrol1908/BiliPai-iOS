import Foundation

/// 上游 home/components/miuix/DampedDragAnimation.kt 的 Swift 对照：悬浮坞阻尼拖拽（速度按跨度归一、主轴/交叉轴触控阈值与 WAIT/START/CANCEL 三态）。
enum DampedDragTrackingModeSpec: String, Equatable { case spring = "SPRING", direct = "DIRECT" }
enum DockDragStartDecisionSpec: String, Equatable { case wait = "WAIT", start = "START", cancel = "CANCEL" }

func normalizeFloatingDockDragVelocity(slotVelocity: Float, rangeStart: Float, rangeEnd: Float) -> Float {
    let span = max(rangeEnd - rangeStart, 1)
    return slotVelocity / span
}

func resolveDockDragStartDecisionSpec(totalDeltaX: Float, totalDeltaY: Float, touchSlop: Float, verticalAxisOnly: Bool, cancelOnCrossAxis: Bool = true) -> DockDragStartDecisionSpec {
    let safeSlop = max(touchSlop, 0)
    let primary = verticalAxisOnly ? abs(totalDeltaY) : abs(totalDeltaX)
    let cross = verticalAxisOnly ? abs(totalDeltaX) : abs(totalDeltaY)
    if max(primary, cross) <= safeSlop { return .wait }
    if cancelOnCrossAxis && cross > primary { return .cancel }
    return .start
}

struct DampedDragAnimationSpec: Equatable {
    var trackingMode: DampedDragTrackingModeSpec
    var initialValue: Float
    var valueRangeStart: Float
    var valueRangeEnd: Float
    var visibilityThreshold: Float
    var initialScale: Float
    var pressedScale: Float
    var usesMiuixIndicatorMotion: Bool
}

func resolveDampedDragAnimationSpec(initialValue: Float, rangeStart: Float, rangeEnd: Float, visibilityThreshold: Float, initialScale: Float, pressedScale: Float, trackingMode: DampedDragTrackingModeSpec, useMiuixIndicatorMotion: Bool, glassIndicator: Bool) -> DampedDragAnimationSpec {
    let lo = min(rangeStart, rangeEnd)
    let hi = max(rangeStart, rangeEnd)
    return DampedDragAnimationSpec(trackingMode: trackingMode, initialValue: min(max(initialValue, lo), hi), valueRangeStart: lo, valueRangeEnd: hi, visibilityThreshold: max(visibilityThreshold, 0), initialScale: initialScale, pressedScale: pressedScale, usesMiuixIndicatorMotion: useMiuixIndicatorMotion && glassIndicator)
}