import Foundation

/// 上游 HomeReturnAnimationPolicy.kt 的 Swift 对照：返回动画抑制时长。
enum HomeReturnAnimationPolicy {
    private static let suppressionBufferMs: Int64 = 40
    private static let tabletExtraMs: Int64 = 40

    static func resolveReturnAnimationSuppressionDurationMs(isTabletLayout: Bool, cardAnimationEnabled: Bool, cardTransitionEnabled: Bool, sharedTransitionDurationMillis: Int = 300, springSettleBufferMs: Int64 = 0) -> Int64 {
        if cardTransitionEnabled {
            return Int64(max(sharedTransitionDurationMillis, 0)) + suppressionBufferMs + springSettleBufferMs + (isTabletLayout ? tabletExtraMs : 0)
        }
        if !cardAnimationEnabled { return 220 }
        return isTabletLayout ? 220 : 240
    }
}