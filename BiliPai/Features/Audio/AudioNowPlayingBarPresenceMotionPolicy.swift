import Foundation

/// 上游 AudioNowPlayingBarPresenceMotionPolicy.kt 的 Swift 对照：NowPlaying 条 presence 出入场时长/透明度/几何因子。
let AUDIO_NOW_PLAYING_PRESENCE_ENTER_DURATION_MILLIS = 300
let AUDIO_NOW_PLAYING_PRESENCE_EXIT_DURATION_MILLIS = 220
let AUDIO_NOW_PLAYING_PRESENCE_REDUCED_MOTION_DURATION_MILLIS = 160
let AUDIO_NOW_PLAYING_PRESENCE_ENTER_SLIDE_DP: Float = 28

enum AudioNowPlayingBarPresenceMotionPolicy {
    static func resolveAudioNowPlayingPresenceDurationMillis(active: Bool, reduceMotion: Bool) -> Int {
        if reduceMotion { return AUDIO_NOW_PLAYING_PRESENCE_REDUCED_MOTION_DURATION_MILLIS }
        return active ? AUDIO_NOW_PLAYING_PRESENCE_ENTER_DURATION_MILLIS : AUDIO_NOW_PLAYING_PRESENCE_EXIT_DURATION_MILLIS
    }

    static func resolveAudioNowPlayingPresenceAlpha(progress: Float) -> Float {
        let clamped = min(max(progress, 0), 1)
        return min(max((clamped - 0.25) / 0.75, 0), 1)
    }

    static func resolveAudioNowPlayingPresenceGeometryFactor(progress: Float) -> Float {
        min(max(progress, 0), 1)
    }
}