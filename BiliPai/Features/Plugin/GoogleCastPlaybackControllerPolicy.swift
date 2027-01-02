import Foundation

/// 上游 plugin/googlecast/GoogleCastPlaybackController.kt 的 Swift 对照：投屏播放状态轮询（500ms 一次、远端媒体缺失宽限 10s 共 20 次；无远端客户端即停）。
let GOOGLE_CAST_POLL_INTERVAL_MS: Int64 = 500
let GOOGLE_CAST_MISSING_MEDIA_GRACE_MS: Int64 = 10000
let GOOGLE_CAST_MAX_MISSING_MEDIA_ATTEMPTS = 20

struct GoogleCastPlaybackState: Equatable {
    var isPlaying: Bool = false
    var currentTimeSeconds: Double = 0
    var durationSeconds: Double = 0
    var mediaTitle: String? = nil
}

func shouldKeepPollingCastMediaStatus(remoteClientExists: Bool, missingMediaAttempts: Int, maxAttempts: Int = GOOGLE_CAST_MAX_MISSING_MEDIA_ATTEMPTS) -> Bool {
    remoteClientExists && missingMediaAttempts < maxAttempts
}

func resolveGoogleCastMissingMediaAttempts(elapsedMs: Int64) -> Int {
    Int(max(elapsedMs, 0) / GOOGLE_CAST_POLL_INTERVAL_MS)
}

func resolveGoogleCastPlaybackState(isPlaying: Bool, currentTimeSeconds: Double, durationSeconds: Double, mediaTitle: String?) -> GoogleCastPlaybackState {
    GoogleCastPlaybackState(isPlaying: isPlaying, currentTimeSeconds: max(currentTimeSeconds, 0), durationSeconds: max(durationSeconds, 0), mediaTitle: mediaTitle)
}