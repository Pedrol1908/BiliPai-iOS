import Foundation

/// 上游 video/playback/loader/PlaybackLoader.kt 的 Swift 对照：播放加载请求配置与结果映射（默认画质/音质/编码偏好、起播意图、HDR/杜比支持）。
struct PlaybackLoadConfig: Equatable {
    var defaultQuality: Int = 64
    var audioQualityPreference: Int = 0
    var videoCodecPreference: String = ""
    var videoSecondCodecPreference: String = ""
    var playWhenReady: Bool = true
    var isAv1Supported: Bool = false
    var isHdrSupported: Bool = false
    var isDolbyVisionSupported: Bool = false
    var playbackSpeed: Float? = nil
}

struct PlaybackLoadRequest: Equatable {
    var bvid: String
    var aid: Int64 = 0
    var cid: Int64 = 0
    var audioLang: String? = nil
}

struct PlaybackLoadOutcome: Equatable {
    var request: PlaybackLoadRequest
    var cachedPositionMs: Int64
    var startedPositionMs: Int64
    var succeeded: Bool
    var errorMessage: String? = nil
}

func resolvePlaybackLoadStartPosition(cachedPositionMs: Int64, playWhenReady: Bool) -> Int64 {
    max(cachedPositionMs, 0)
}

func makePlaybackLoadOutcome(request: PlaybackLoadRequest, cachedPositionMs: Int64, success: Bool, errorMessage: String? = nil) -> PlaybackLoadOutcome {
    PlaybackLoadOutcome(request: request, cachedPositionMs: max(cachedPositionMs, 0), startedPositionMs: max(cachedPositionMs, 0), succeeded: success, errorMessage: success ? nil : errorMessage)
}

func isValidPlaybackLoadRequest(_ request: PlaybackLoadRequest) -> Bool {
    !request.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || request.aid > 0 || request.cid > 0
}