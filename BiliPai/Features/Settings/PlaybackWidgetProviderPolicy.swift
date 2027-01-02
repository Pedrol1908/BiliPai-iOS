import Foundation

/// 上游 widget/PlaybackWidgetProvider.kt 的 Swift 对照：播放小组件（播放/暂停/下一首动作、当前媒体标题封面、隐私锁隐藏内容、活跃播放器优先与后台音频回退）。
struct PlaybackWidgetProviderSpec: Equatable {
    var available: Bool
    var isPlaying: Bool
    var title: String?
    var coverUrl: String?
    var privacyLocked: Bool
    var targetsActiveVideoPlayer: Bool
    var fallsBackToBackgroundAudio: Bool
    var canNext: Bool
}

func resolvePlaybackWidgetProviderSpec(isPlaying: Bool, title: String?, coverUrl: String?, privacyLocked: Bool, hasActiveVideoPlayer: Bool, hasBackgroundAudio: Bool) -> PlaybackWidgetProviderSpec {
    let available = (hasActiveVideoPlayer || hasBackgroundAudio) && !privacyLocked
    let shownTitle: String? = privacyLocked ? "已隐藏播放内容" : title
    return PlaybackWidgetProviderSpec(available: available, isPlaying: isPlaying, title: shownTitle, coverUrl: privacyLocked ? nil : coverUrl, privacyLocked: privacyLocked, targetsActiveVideoPlayer: hasActiveVideoPlayer, fallsBackToBackgroundAudio: !hasActiveVideoPlayer && hasBackgroundAudio, canNext: available)
}

func resolvePlaybackWidgetToggleAction(isPlaying: Bool) -> String { isPlaying ? "PAUSE" : "PLAY" }