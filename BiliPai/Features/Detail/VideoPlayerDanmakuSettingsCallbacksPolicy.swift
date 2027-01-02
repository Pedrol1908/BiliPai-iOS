import Foundation

/// 上游 video/ui/section/VideoPlayerDanmakuSettingsCallbacks.kt 的 Swift 对照：播放器弹幕设置回调（切换取反并写入当前作用域、关闭即清屏、记录开关事件、滑杆预览应用）。
struct VideoPlayerDanmakuSettingsCallbacksSpec: Equatable {
    var currentEnabled: Bool
    var nextEnabled: Bool
    var clearsDanmakuOnDisable: Bool
    var persistsInActiveScope: Bool
    var logsToggleAnalytics: Bool
    var activeScope: String
}

func resolveVideoPlayerDanmakuSettingsCallbacksSpec(currentEnabled: Bool, activeScope: String) -> VideoPlayerDanmakuSettingsCallbacksSpec {
    let next = !currentEnabled
    return VideoPlayerDanmakuSettingsCallbacksSpec(currentEnabled: currentEnabled, nextEnabled: next, clearsDanmakuOnDisable: next == false, persistsInActiveScope: true, logsToggleAnalytics: true, activeScope: activeScope)
}

func shouldClearDanmakuOnToggleOff(_ nextEnabled: Bool) -> Bool { !nextEnabled }
func shouldApplyDanmakuSliderPreviewImmediately() -> Bool { true }