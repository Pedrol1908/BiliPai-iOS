import Foundation

/// 上游 home/components/miuix/InteractiveHighlightMotionSpec.kt 的 Swift 对照：交互高亮按压/位置弹簧参数（与全局按压高亮共用同一组定义）。
struct InteractiveHighlightSpringSpec: Equatable {
    var mass: Double
    var stiffness: Double
    var dampingRatio: Double
}

func interactiveHighlightPressSpec() -> InteractiveHighlightSpringSpec {
    InteractiveHighlightSpringSpec(mass: 1.0, stiffness: 900.0, dampingRatio: 0.85)
}

func interactiveHighlightPositionSpec() -> InteractiveHighlightSpringSpec {
    InteractiveHighlightSpringSpec(mass: 1.0, stiffness: 700.0, dampingRatio: 0.9)
}