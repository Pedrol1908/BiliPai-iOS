import Foundation

/// 上游 download/OfflineVideoPlayerScreen.kt 的 Swift 对照：离线视频播放页（持久化 scope 独立于组合生命周期、弹幕管理器键 offline:{taskId}、横竖屏弹幕设置范围、系统音乐流最大音量与两指倍速手势开关、Snackbar Short 反馈）。
let OFFLINE_DANMAKU_MANAGER_KEY_PREFIX = "offline:"
let OFFLINE_FEEDBACK_SNACKBAR_DURATION = "Short"

struct OfflineVideoPlayerConfigSpec: Equatable {
    var currentTaskId: String
    var hasVerifiedEpisodeFile: Bool = false
    var isLandscape: Bool = false
    var twoFingerVerticalSpeedEnabled: Bool = false
    var twoFingerHorizontalSpeedEnabled: Bool = false
    var longPressSpeedLockEnabled: Bool = false
    var longPressSpeedLockFeedbackEnabled: Bool = false
    var longPressSpeedHintHidden: Bool = false
}

func offlineDanmakuManagerKeySpec(taskId: String) -> String {
    "\(OFFLINE_DANMAKU_MANAGER_KEY_PREFIX)\(taskId)"
}

func resolveOfflineDanmakuSettingsScopeNameSpec(isLandscape: Bool) -> String {
    isLandscape ? "LANDSCAPE" : "PORTRAIT"
}

func shouldShowOfflineFeedbackSpec(feedbackMessage: String) -> Bool {
    !feedbackMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func clampedOfflineSystemMusicVolumeStepSpec(rawStep: Int, maxVolume: Int) -> Int {
    min(max(rawStep, 0), max(maxVolume, 0))
}