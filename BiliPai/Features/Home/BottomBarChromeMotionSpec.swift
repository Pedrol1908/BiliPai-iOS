import Foundation

/// 上游 BottomBarChromeMotionSpec.kt 的 Swift 对照：底栏形变/内容/点击脉冲动效规格。
enum BottomBarChromeMotionSpec {
    static let dockWidthDurationMs = 260
    static let chromeHeightDurationMs = 220
    static let searchGapDurationMs = 240
    static let contentVisibilityDurationMs = 180
    static let tapReleaseDurationMs = 240
    static let searchMorphDamping: Float = 0.82
    static let searchMorphStiffness: Float = 360
    static let clickPulseDamping: Float = 0.55
    static let clickPulseStiffness: Float = 700
    static let searchHoldDamping: Float = 0.62
    static let searchHoldStiffness: Float = 560
}