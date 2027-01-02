import Foundation

/// 上游 video/screen/VideoDetailTransitionHost.kt 的 Swift 对照：详情共享过渡宿主（共享边界启用、进度驱动圆角与缩放、后台填充与降动效直切）。
struct VideoDetailTransitionHostSpec: Equatable {
    var sharedBoundsEnabled: Bool
    var progress: Float
    var cornerRadiusDp: Float
    var backgroundColorAlpha: Float
    var animates: Bool
}

func resolveVideoDetailTransitionHostSpec(sharedBoundsEnabled: Bool, progress: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> VideoDetailTransitionHostSpec {
    let motion = componentMotionEnabled && !reduceMotion
    let p = motion ? min(max(progress, 0), 1) : (sharedBoundsEnabled ? 1 : 0)
    return VideoDetailTransitionHostSpec(sharedBoundsEnabled: sharedBoundsEnabled, progress: p, cornerRadiusDp: 16 * (1 - p), backgroundColorAlpha: 1 - p * 0.6, animates: motion)
}

func shouldAnimateVideoDetailTransition(componentMotionEnabled: Bool, reduceMotion: Bool) -> Bool { componentMotionEnabled && !reduceMotion }