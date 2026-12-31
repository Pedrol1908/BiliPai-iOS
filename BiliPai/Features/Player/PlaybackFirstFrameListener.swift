import Foundation

/// 上游 PlaybackFirstFrameTracker.kt 的 Swift 对照：按播放器媒体记录首帧渲染与已播放状态。
final class PlaybackFirstFrameListener {
    private(set) var hasRenderedFirstFrame = false
    private(set) var hasPlayed = false

    func onIsPlayingChanged(_ isPlaying: Bool) { if isPlaying { hasPlayed = true } }
    func resetForStartupSeek() { hasRenderedFirstFrame = false }
    func onRenderedFirstFrame() { hasRenderedFirstFrame = true }

    func onMediaItemTransition(reasonIsRepeat: Bool) {
        if !reasonIsRepeat { hasRenderedFirstFrame = false; hasPlayed = false }
    }

    func onPlaybackStateChanged(stateIsIdle: Bool) {
        if stateIsIdle { hasRenderedFirstFrame = false; hasPlayed = false }
    }
}