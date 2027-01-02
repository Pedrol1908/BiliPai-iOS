import Foundation

/// 上游 video/ui/section/VideoPlayerGestureFeedback.kt 的 Swift 对照：播放器手势反馈（长按解锁提示 3.5s 自动隐藏、快进快退/方向提示/恢复画面按钮与倍速光环徽标门控）。
let LONG_PRESS_UNLOCK_HINT_AUTO_HIDE_MS: Int64 = 3_500

struct VideoPlayerGestureFeedbackSpec: Equatable {
    var showsSeekPreview: Bool
    var showsSeekCancelHint: Bool
    var showsOrientationHint: Bool
    var showsRestorePictureButton: Bool
    var showsSpeedLockZones: Bool
    var autoHideUnlockHintAtMs: Int64?
}

func resolveVideoPlayerGestureFeedbackSpec(seekActive: Bool, seekCancelable: Bool, orientationChanged: Bool, pictureRestored: Bool, longPressSpeedActive: Bool, isScreenLocked: Bool) -> VideoPlayerGestureFeedbackSpec {
    VideoPlayerGestureFeedbackSpec(showsSeekPreview: seekActive && !isScreenLocked, showsSeekCancelHint: seekActive && seekCancelable, showsOrientationHint: orientationChanged && !isScreenLocked, showsRestorePictureButton: pictureRestored && !isScreenLocked, showsSpeedLockZones: longPressSpeedActive, autoHideUnlockHintAtMs: longPressSpeedActive ? LONG_PRESS_UNLOCK_HINT_AUTO_HIDE_MS : nil)
}