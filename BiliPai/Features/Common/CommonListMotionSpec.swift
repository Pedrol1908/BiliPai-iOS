import Foundation

/// 上游 CommonListMotionSpec.kt 的 Swift 对照：通用列表共享元素弹簧参数。
struct CommonListSpringSpec: Equatable {
    let dampingRatio: Float
    let stiffness: Float
}

enum CommonListMotionSpec {
    static func sharedBoundsMotionSpec() -> CommonListSpringSpec {
        CommonListSpringSpec(dampingRatio: 0.82, stiffness: 260)
    }
}