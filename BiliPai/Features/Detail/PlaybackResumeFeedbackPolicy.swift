import Foundation

/// 上游 video/ui/section/PlaybackResumeFeedback.kt 的 Swift 对照：恢复播放提示展示门控、2 秒截止时间与底部内边距选择。
let PLAYBACK_RESUME_FEEDBACK_DURATION_MS: Int64 = 2_000

func shouldPresentPlaybackResumeFeedback(mediaKey: String?, messageMediaKey: String?, ready: Bool, isResumed: Bool) -> Bool {
    guard let mediaKey, let messageMediaKey, mediaKey == messageMediaKey else { return false }
    return ready && isResumed
}

func resolvePlaybackResumeDeadlineMs(existingDeadlineMs: Int64?, nowElapsedMs: Int64) -> Int64 {
    existingDeadlineMs ?? (nowElapsedMs + PLAYBACK_RESUME_FEEDBACK_DURATION_MS)
}

func resolvePlaybackResumeDismissDelayMs(deadlineMs: Int64, nowElapsedMs: Int64) -> Int64 {
    max(deadlineMs - nowElapsedMs, 0)
}

func shouldShowPlaybackResumeFeedback(canPresent: Bool, deadlineMs: Int64?, nowElapsedMs: Int64) -> Bool {
    if !canPresent { return false }
    if let deadlineMs { return deadlineMs > nowElapsedMs }
    return true
}

func resolvePlaybackResumeBottomPaddingDp(controlsVisible: Bool, fullscreen: Bool) -> Int {
    if !controlsVisible { return 12 }
    return fullscreen ? 112 : 64
}

func shouldClearPlaybackResumeMessage(pendingMediaKey: String?, subjectMediaKey: String?) -> Bool {
    guard let pendingMediaKey, let subjectMediaKey else { return false }
    return pendingMediaKey != subjectMediaKey
}