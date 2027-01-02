import Foundation

/// 上游 video/ui/components/AnimatedGesturePercentText.kt 的 Swift 对照：手势百分比文本动效（0..100 钳制判定增/减/无方向；变化触感；上下滑入淡出切换与弹簧）。
enum GesturePercentTransitionDirection: String, Equatable {
    case none = "NONE", increase = "INCREASE", decrease = "DECREASE"
}

func resolveGesturePercentTransitionDirection(previousPercent: Int, currentPercent: Int) -> GesturePercentTransitionDirection {
    let previous = min(max(previousPercent, 0), 100)
    let current = min(max(currentPercent, 0), 100)
    if current > previous { return .increase }
    if current < previous { return .decrease }
    return .none
}

struct AnimatedGesturePercentTextSpec: Equatable {
    var percent: Int
    var direction: GesturePercentTransitionDirection
    var triggersHaptic: Bool
    var slidesVertically: Bool = true
    var fadesDuringTransition: Bool = true
    var usesSpringResize: Bool = true
}

func resolveAnimatedGesturePercentTextSpec(previousPercent: Int, currentPercent: Int, hapticsEnabled: Bool) -> AnimatedGesturePercentTextSpec {
    let percent = min(max(currentPercent, 0), 100)
    let direction = resolveGesturePercentTransitionDirection(previousPercent: previousPercent, currentPercent: percent)
    return AnimatedGesturePercentTextSpec(percent: percent, direction: direction, triggersHaptic: hapticsEnabled && direction != .none)
}