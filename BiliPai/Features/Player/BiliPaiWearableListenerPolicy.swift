import Foundation

/// 上游 wear/BiliPaiWearableListenerService.kt 的 Swift 对照：Wear OS 腕上遥控手机端（优先调度活跃视频播放器，无活跃视频时接管后台听视频进程；遵守隐私锁与主线程访问）。
let WEAR_REMOTE_COMMAND_TIMEOUT_MS: Int64 = 3000

struct WearableRemoteCommandTarget: Equatable {
    var path: String
    var prefersActiveVideoPlayer: Bool = true
    var fallsBackToBackgroundAudio: Bool = true
    var respectsPrivacyLock: Bool = true
    var requiresMainThreadPlayerAccess: Bool = true
    var timeoutMs: Int64 = WEAR_REMOTE_COMMAND_TIMEOUT_MS
}

func resolveWearableRemoteCommandTarget(path: String, hasActiveVideoPlayer: Bool, hasBackgroundAudio: Bool) -> String? {
    if hasActiveVideoPlayer { return "ACTIVE_VIDEO_PLAYER" }
    if hasBackgroundAudio { return "BACKGROUND_AUDIO_SERVICE" }
    return nil
}

func shouldIgnoreWearableRemoteCommandWhenPrivacyLocked(privacyLocked: Bool, requiresPlayerAccess: Bool) -> Bool {
    privacyLocked && requiresPlayerAccess
}

func resolveWearableCommandPlaybackDecision(isPlaying: Bool, command: String) -> String {
    switch command {
    case "PLAY": return isPlaying ? "NOOP" : "PLAY"
    case "PAUSE": return isPlaying ? "PAUSE" : "NOOP"
    case "TOGGLE": return isPlaying ? "PAUSE" : "PLAY"
    case "NEXT": return "NEXT"
    case "PREVIOUS": return "PREVIOUS"
    default: return "UNSUPPORTED"
    }
}