import Foundation

/// 上游 home/components/miuix/InteractiveHighlight.kt 的 Swift 对照：Miuix 交互高亮（按压进度与位置动画、连续圆角；可复用外部按压弹簧进度；指针光与动效光叠加不互替）。
struct InteractiveHighlightSpec: Equatable {
    var pressProgress: Float
    var motionProgress: Float
    var combinedProgress: Float
    var positionX: Float
    var positionY: Float
    var continuousCorners: Bool
    var usesExternalPressProgress: Bool
    var combinesMotionLight: Bool
}

func resolveInteractiveHighlightSpec(pressProgress: Float, motionProgress: Float, positionX: Float, positionY: Float, continuousCorners: Bool, hasExternalPressProvider: Bool, hasMotionProvider: Bool) -> InteractiveHighlightSpec {
    let press = min(max(pressProgress, 0), 1)
    let motion = min(max(motionProgress, 0), 1)
    let combined = max(press, motion)
    return InteractiveHighlightSpec(pressProgress: press, motionProgress: motion, combinedProgress: combined, positionX: positionX, positionY: positionY, continuousCorners: continuousCorners, usesExternalPressProgress: hasExternalPressProvider, combinesMotionLight: hasMotionProvider)
}

func shouldReplacePointerHighlightWithMotionHighlight() -> Bool { false }