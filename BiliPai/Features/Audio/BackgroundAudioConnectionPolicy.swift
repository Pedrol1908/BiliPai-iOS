import Foundation

/// 上游 audio/player/BackgroundAudioConnection.kt 的 Swift 对照：后台音频独立进程连接（等待超时视为远端失败可恢复而非调用方取消；连接超时与命令会话调用）。
let BACKGROUND_AUDIO_CONNECT_TIMEOUT_MS: Int64 = 5000

enum BackgroundAudioConnectionOutcome: String, Equatable {
    case success = "SUCCESS"
    case timeout = "TIMEOUT"
    case cancelled = "CANCELLED"
    case remoteFailure = "REMOTE_FAILURE"
}

func resolveBackgroundAudioConnectionOutcome(timedOut: Bool, cancelled: Bool, failed: Bool) -> BackgroundAudioConnectionOutcome {
    if cancelled { return .cancelled }
    if timedOut { return .timeout }
    return failed ? .remoteFailure : .success
}

func resolveBackgroundAudioCallTimeoutMs(elapsedMs: Int64, timeoutMs: Int64 = BACKGROUND_AUDIO_CONNECT_TIMEOUT_MS) -> Int64 {
    max(timeoutMs - max(elapsedMs, 0), 0)
}

func shouldTreatBackgroundAudioTimeoutAsRemoteFailure() -> Bool { true }
func shouldCancelBackgroundAudioFutureOnCoroutineCancellation() -> Bool { true }