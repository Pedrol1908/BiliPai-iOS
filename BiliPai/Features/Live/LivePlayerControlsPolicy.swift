import Foundation

/// 上游 live/components/LivePlayerControls.kt 的 Swift 对照：直播播放器控件（上下渐变遮罩、手势区划分、字幕/批量弹幕/横屏发送胶囊与控件自动隐藏显隐效果）。
struct LivePlayerControlsSpec: Equatable {
    var showsTopScrim: Bool
    var showsBottomScrim: Bool
    var showsDanmakuControls: Bool
    var showsLandscapeSendPill: Bool
    var controlsVisible: Bool
    var subtitleText: String?
    var isFullscreen: Bool
}

func resolveLivePlayerControlsSpec(controlsVisible: Bool, isFullscreen: Bool, subtitleText: String?, danmakuEnabled: Bool) -> LivePlayerControlsSpec {
    let sub = subtitleText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return LivePlayerControlsSpec(showsTopScrim: controlsVisible, showsBottomScrim: controlsVisible, showsDanmakuControls: controlsVisible && danmakuEnabled, showsLandscapeSendPill: isFullscreen && controlsVisible, controlsVisible: controlsVisible, subtitleText: sub.isEmpty ? nil : sub, isFullscreen: isFullscreen)
}

func livePlayerControlsAutoHideDelayMsSpec() -> Int64 { 3_500 }