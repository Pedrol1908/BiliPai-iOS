import Foundation

/// 上游 HomeTopTabMotionSpec.kt 的 Swift 对照：首页顶部分类切换动效时长。
enum HomeTopTabMotionSpec {
    static let iosCapsuleDurationMs = 260
    static let nativeMD3SelectionDurationMs = 240
    static let glassCapsuleDamping: Float = 0.82
    static let glassCapsuleStiffness: Float = 360
}