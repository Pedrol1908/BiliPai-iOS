import Foundation

/// 上游 video/ui/overlay/PlaybackButtonComponents.kt 的 Swift 对照：播放/暂停覆盖按钮图标、无障碍描述与白色着色。
struct OverlayPlaybackButtonSpec: Equatable {
    var isPlaying: Bool
    var iconName: String
    var contentDescription: String
    var tintHex: UInt32 = 0xFFFFFF
    var outerSizeDp: Float
    var glyphSizeDp: Float
}

func resolveOverlayPlaybackButtonSpec(isPlaying: Bool, outerSizeDp: Float, glyphSizeDp: Float) -> OverlayPlaybackButtonSpec {
    OverlayPlaybackButtonSpec(isPlaying: isPlaying, iconName: isPlaying ? "pause" : "play_arrow", contentDescription: isPlaying ? "暂停" : "播放", tintHex: 0xFFFFFF, outerSizeDp: max(outerSizeDp, 0), glyphSizeDp: max(glyphSizeDp, 0))
}

func toggleOverlayPlaybackButtonState(_ isPlaying: Bool) -> Bool { !isPlaying }