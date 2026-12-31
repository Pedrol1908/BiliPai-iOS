import Foundation

/// 上游 SideBarMotionSpec.kt 的 Swift 对照：导航图标跨选缩放/抬升/摇摆与弹簧参数。
let NavigationSelectionScale: Float = 1.1
let FloatingBottomBarSelectionScale: Float = 1.1
let FloatingBottomBarSelectionLiftDp: Float = 2
let NavigationSelectionWobbleDegrees: Float = 4
let NavigationSelectionCounterWobbleDegrees: Float = -3

struct NavigationSpringSpec: Equatable {
    let dampingRatio: Float
    let stiffness: Float
}

struct NavigationSelectionTransform {
    var scale: () -> Float
    var rotationDegrees: () -> Float
}

enum SideBarMotionSpec {
    static func resolveNavigationIconCrossScale(enabled: Bool, coverage: Float) -> Float {
        if !enabled { return 1 }
        let progress = min(max(coverage, 0), 1)
        let transitionArc = sin(Float.pi * progress)
        return 1 + (FloatingBottomBarSelectionScale - 1) * transitionArc
    }

    static func resolveNavigationIconSelectionLiftDp(scale: Float) -> Float {
        let denominator = FloatingBottomBarSelectionScale - 1
        if denominator <= 0 { return 0 }
        let progress = min(max((scale - 1) / denominator, 0), 1)
        return FloatingBottomBarSelectionLiftDp * progress
    }

    static func navigationSelectionScaleMotionSpec() -> NavigationSpringSpec {
        NavigationSpringSpec(dampingRatio: 0.72, stiffness: 420)
    }

    static func navigationSelectionWobbleMotionSpec() -> NavigationSpringSpec {
        NavigationSpringSpec(dampingRatio: 0.62, stiffness: 720)
    }
}