import Foundation

/// 上游 video/screen/LargeScreenInWindowFullscreenMotion.kt 的 Swift 对照：大屏窗口内全屏动效（内联槽位直角、进入/退出弹簧进度、变换原点与圆角保持 0）。
struct LargeScreenInWindowFullscreenMotionSpec: Equatable {
    var fullscreen: Bool
    var progress: Float
    var cornerRadiusDp: Float
    var usesRectangleShape: Bool = true
    var transformOrigin: String = "TOP_CENTER"
    var animates: Bool
}

func resolveLargeScreenInWindowFullscreenMotionSpec(fullscreen: Bool, targetProgress: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> LargeScreenInWindowFullscreenMotionSpec {
    let motion = componentMotionEnabled && !reduceMotion
    let p = motion ? min(max(targetProgress, 0), 1) : (fullscreen ? 1 : 0)
    return LargeScreenInWindowFullscreenMotionSpec(fullscreen: fullscreen, progress: p, cornerRadiusDp: 0, animates: motion)
}

func resolveLargeScreenInWindowFullscreenScale(progress: Float, inlineScale: Float = 0.8) -> Float {
    let p = min(max(progress, 0), 1)
    return inlineScale + (1 - inlineScale) * p
}