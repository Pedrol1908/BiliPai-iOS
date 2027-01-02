import Foundation

/// 上游 video/ui/section/VideoPlayerSectionEffects.kt 的 Swift 对照：播放器副作用规范（片尾倒计时门控、长按锁定倍速重施、0.001 速度比较阈值与锁屏清理）。
struct VideoPlayerEndCountdownSpec: Equatable {
    var active: Bool
    var hiddenReason: String
}

func resolveVideoPlayerEndCountdownSpec(enabled: Bool, dismissed: Bool, hasNextVideo: Bool, isInPipMode: Bool, playbackWorkAllowed: Bool) -> VideoPlayerEndCountdownSpec {
    if !enabled { return VideoPlayerEndCountdownSpec(active: false, hiddenReason: "DISABLED") }
    if dismissed { return VideoPlayerEndCountdownSpec(active: false, hiddenReason: "DISMISSED") }
    if !hasNextVideo { return VideoPlayerEndCountdownSpec(active: false, hiddenReason: "NO_NEXT_VIDEO") }
    if isInPipMode { return VideoPlayerEndCountdownSpec(active: false, hiddenReason: "PIP") }
    if !playbackWorkAllowed { return VideoPlayerEndCountdownSpec(active: false, hiddenReason: "LIFECYCLE") }
    return VideoPlayerEndCountdownSpec(active: true, hiddenReason: "")
}

func shouldReapplyLockedLongPressSpeedSpec(longPressSpeedLocked: Bool, isLongPressing: Bool, observedPlaybackSpeed: Float, lockedLongPressSpeed: Float, epsilon: Float = 0.001) -> Bool {
    longPressSpeedLocked && isLongPressing && abs(observedPlaybackSpeed - lockedLongPressSpeed) > epsilon
}

func videoPlayerPlaybackParametersDiffer(currentSpeed: Float, safeSpeed: Float, currentPitch: Float, safePitch: Float, epsilon: Float = 0.001) -> Bool {
    abs(currentSpeed - safeSpeed) > epsilon || abs(currentPitch - safePitch) > epsilon
}

func shouldClearVideoPlayerScreenLockSpec(isFullscreen: Bool, isInPipMode: Bool, isPortraitFullscreen: Bool) -> Bool {
    !isFullscreen && !isPortraitFullscreen || isInPipMode
}