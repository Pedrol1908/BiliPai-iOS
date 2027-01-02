import Foundation

/// 上游 video/screen/LargeScreenVideoPlayerTransitionHost.kt 的 Swift 对照：大屏视频转场（0..1 透明度钳制、根/播放器坐标 1px 门槛、0.5px 原点变更阈值与 0.55 状态栏遮罩）。
let LARGE_SCREEN_STATUS_BAR_SCRIM_ALPHA: Float = 0.55
let LARGE_SCREEN_TRANSITION_ORIGIN_EPSILON: Float = 0.5

struct LargeScreenTransitionBoundsSpec: Equatable {
    var x: Float
    var y: Float
    var width: Float
    var height: Float
}

func clampLargeScreenTransitionAlpha(_ alpha: Float) -> Float { min(max(alpha, 0), 1) }

func shouldAcceptLargeScreenTransitionBounds(width: Float, height: Float, frozen: Bool, hasExistingBounds: Bool) -> Bool {
    if frozen && hasExistingBounds { return false }
    return width > 1 && height > 1
}

func shouldUpdateLargeScreenPlayerOrigin(previous: LargeScreenTransitionBoundsSpec?, next: LargeScreenTransitionBoundsSpec) -> Bool {
    guard let previous = previous else { return true }
    return abs(previous.x - next.x) > LARGE_SCREEN_TRANSITION_ORIGIN_EPSILON || abs(previous.y - next.y) > LARGE_SCREEN_TRANSITION_ORIGIN_EPSILON
}

func resolveLargeScreenStatusBarScrimAlpha(alpha: Float) -> Float {
    let clamped = clampLargeScreenTransitionAlpha(alpha)
    return LARGE_SCREEN_STATUS_BAR_SCRIM_ALPHA * clamped
}