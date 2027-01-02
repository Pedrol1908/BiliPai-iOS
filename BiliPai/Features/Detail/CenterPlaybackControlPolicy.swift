import Foundation

/// 上游 video/ui/overlay/CenterPlaybackControl.kt 的 Swift 对照：播放器中央播放/暂停控制（播放中显示暂停、暂停显示播放；圆形表面与描边；淡入淡出显隐）。
struct CenterPlaybackControlSpec: Equatable {
    var visible: Bool
    var isPlaying: Bool
    var iconName: String
    var circularSurface: Bool = true
    var hasBorder: Bool = true
    var fadeTransition: Bool = true
    var minTouchSizeDp: Float = 48
}

func resolveCenterPlaybackControlSpec(controlsVisible: Bool, isPlaying: Bool, playerReady: Bool) -> CenterPlaybackControlSpec {
    CenterPlaybackControlSpec(visible: controlsVisible && playerReady, isPlaying: isPlaying, iconName: isPlaying ? "pause" : "play_arrow")
}

func shouldToggleCenterPlaybackOnTap(isPlaying: Bool) -> Bool { true }
func resolveCenterPlaybackToggleIcon(isPlaying: Bool) -> String { isPlaying ? "pause" : "play_arrow" }