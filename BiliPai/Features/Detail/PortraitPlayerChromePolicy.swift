import Foundation

/// 上游 video/ui/overlay/PortraitPlayerChrome.kt 的 Swift 对照：竖屏播放器控件（播放/暂停、字幕开关、选集、退出全屏、顶部渐变遮罩与自动隐藏）。
struct PortraitPlayerChromeSpec: Equatable {
    var visible: Bool
    var isPlaying: Bool
    var subtitlesEnabled: Bool
    var canOpenEpisodes: Bool
    var canExitFullscreen: Bool
    var usesTopGradientScrim: Bool = true
    var autoHideMillis: Int64 = 3500
}

func resolvePortraitPlayerChromeSpec(visible: Bool, isPlaying: Bool, subtitlesEnabled: Bool, hasEpisodes: Bool, isFullscreen: Bool) -> PortraitPlayerChromeSpec {
    PortraitPlayerChromeSpec(visible: visible, isPlaying: isPlaying, subtitlesEnabled: subtitlesEnabled, canOpenEpisodes: hasEpisodes, canExitFullscreen: isFullscreen)
}

func shouldHidePortraitChrome(idleMs: Int64, delayMs: Int64 = 3500) -> Bool { idleMs >= delayMs }