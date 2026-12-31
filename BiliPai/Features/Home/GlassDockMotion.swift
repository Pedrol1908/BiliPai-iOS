import Foundation

/// 上游 GlassDockMotion.kt 的 Swift 对照：玻璃底栏形变弹簧（标准/弹性）与联动底栏展开方向判定。
enum GlassMotionStyle: Equatable { case standard, elastic }

struct GlassDockSpringParameters: Equatable {
    let dampingRatio: Float
    let stiffness: Float
}

private func glassMorphStiffness(_ response: Float) -> Float {
    Float(pow(2.0 * Double.pi / Double(response), 2.0))
}

func glassDockMorphSpring(style: GlassMotionStyle, expanding: Bool) -> GlassDockSpringParameters {
    switch style {
    case .standard: return GlassDockSpringParameters(dampingRatio: 0.76, stiffness: glassMorphStiffness(0.36))
    case .elastic: return GlassDockSpringParameters(dampingRatio: 0.76, stiffness: glassMorphStiffness(expanding ? 0.38 : 0.36))
    }
}

func glassDockHorizontalMorphSpring(glassEnabled: Bool, style: GlassMotionStyle, expanding: Bool) -> GlassDockSpringParameters {
    if !glassEnabled { return glassDockMorphSpring(style: .standard, expanding: expanding) }
    return expanding ? GlassDockSpringParameters(dampingRatio: 0.86, stiffness: glassMorphStiffness(0.34)) : GlassDockSpringParameters(dampingRatio: 0.74, stiffness: glassMorphStiffness(0.36))
}

func glassDockVerticalMorphSpring(glassEnabled: Bool, style: GlassMotionStyle, expanding: Bool) -> GlassDockSpringParameters {
    if !glassEnabled { return glassDockMorphSpring(style: .standard, expanding: expanding) }
    return expanding ? GlassDockSpringParameters(dampingRatio: 0.78, stiffness: glassMorphStiffness(0.30)) : GlassDockSpringParameters(dampingRatio: 0.76, stiffness: glassMorphStiffness(0.43))
}

func linkedDockMotionExpanding(initial: LinkedDockPhase, target: LinkedDockPhase) -> Bool {
    target == .expanded || (initial != .expanded && (target == .search || target == .compact))
}