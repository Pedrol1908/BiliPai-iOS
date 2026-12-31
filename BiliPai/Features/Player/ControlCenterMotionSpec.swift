import Foundation

/// 上游 ControlCenterMotionSpec.kt 的 Swift 对照：控制中心液态玻璃面板拖拽进度、关闭判定、释放速度钳制与弹簧规格。
struct ControlCenterSpringSpec: Equatable {
    let dampingRatio: Float
    let stiffness: Float
    let visibilityThreshold: Float
}

enum ControlCenterMotionSpec {
    static let maxOverExpansion: Float = 0.25
    private static let dragResistance: Float = 0.35
    private static let releaseVelocityThreshold: Float = 2.5
    private static let closeProgressThreshold: Float = 0.65

    static func dragProgress(progress: Float, openingDelta: Float) -> Float {
        let next = progress + openingDelta
        let resisted: Float
        if openingDelta <= 0 || next <= 1 {
            resisted = next
        } else if progress < 1 {
            resisted = 1 + (next - 1) * dragResistance
        } else {
            resisted = progress + openingDelta * dragResistance
        }
        return min(max(resisted, 0), 1 + maxOverExpansion)
    }

    static func shouldClose(openProgress: Float, openingVelocity: Float) -> Bool {
        if openingVelocity <= -releaseVelocityThreshold { return true }
        if openingVelocity >= releaseVelocityThreshold { return false }
        return openProgress < closeProgressThreshold
    }

    static func releaseVelocity(_ velocity: Float) -> Float {
        min(max(velocity, -4), 4)
    }

    /// 对应 GlassMorphSprings.Return(0.76, 0.36) 与 Expand(0.76, 0.38)；stiffness = (2π / response)^2。
    static func springSpec(closing: Bool) -> ControlCenterSpringSpec {
        let response: Float = closing ? 0.36 : 0.38
        let damping: Float = 0.76
        let stiffness = Float(pow(2.0 * Double.pi / Double(response), 2.0))
        return ControlCenterSpringSpec(dampingRatio: damping, stiffness: stiffness, visibilityThreshold: 0.001)
    }
}