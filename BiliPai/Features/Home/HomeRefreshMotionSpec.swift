import Foundation

/// 上游 HomeRefreshMotionSpec.kt 的 Swift 对照：下拉刷新各平台弹簧参数。
struct HomeSpringSpec: Equatable {
    let dampingRatio: Float
    let stiffness: Float?
}

enum HomeRefreshMotionSpec {
    static func md3RefreshAlpha() -> HomeSpringSpec { HomeSpringSpec(dampingRatio: 0.82, stiffness: nil) }
    static func md3RefreshScale() -> HomeSpringSpec { HomeSpringSpec(dampingRatio: 0.7, stiffness: 360) }
    static func iosRefreshArrow() -> HomeSpringSpec { HomeSpringSpec(dampingRatio: 0.9, stiffness: 540) }
    static func iosRefreshAlpha() -> HomeSpringSpec { HomeSpringSpec(dampingRatio: 0.92, stiffness: 620) }
    static func iosRefreshScale() -> HomeSpringSpec { HomeSpringSpec(dampingRatio: 0.9, stiffness: 620) }
}
