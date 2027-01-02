import Foundation

/// 上游 plugin/googlecast/Media3CastPlaybackController.kt 的 Swift 对照：Media3 Cast 播放控制（本地/远端切换、CastPlayer 会话可用性、媒体良性元数据与错误）。
struct Media3CastPlaybackControllerSpec: Equatable {
    var castAvailable: Bool
    var sessionActive: Bool
    var isRemotePlayback: Bool
    var mediaId: String?
    var title: String?
    var playbackState: String
    var errorMessage: String?
}

func resolveMedia3CastPlaybackControllerSpec(castAvailable: Bool, sessionActive: Bool, mediaId: String?, title: String?, isPlaying: Bool, errorMessage: String?) -> Media3CastPlaybackControllerSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let remote = castAvailable && sessionActive && trimmed.isEmpty
    return Media3CastPlaybackControllerSpec(castAvailable: castAvailable, sessionActive: sessionActive, isRemotePlayback: remote, mediaId: mediaId, title: title, playbackState: isPlaying ? "PLAYING" : "PAUSED", errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func shouldSwitchToCastPlayer(castAvailable: Bool, sessionActive: Bool) -> Bool { castAvailable && sessionActive }
func shouldFallbackToLocalPlayerOnCastError(errorMessage: String?) -> Bool { !(errorMessage?.isEmpty ?? true) }