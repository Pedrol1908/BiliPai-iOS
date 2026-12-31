import Foundation

/// 上游 PlayerLifecyclePlaybackPolicy.kt 的 Swift 对照：播放器生命周期暂停/恢复意图判定。
enum PlayerLifecyclePlaybackPolicy {
    static let stateIdle = 1
    static let stateBuffering = 2
    static let stateReady = 3
    static let stateEnded = 4
    static let suppressionReasonNone = 0
    static let reasonUserRequest = 1
    static let reasonAudioFocusLoss = 2
    static let reasonAudioBecomingNoisy = 3
    static let reasonRemote = 4
    static let reasonEndOfMediaItem = 5

    static func isPlaybackActiveForLifecycle(isPlaying: Bool, playWhenReady: Bool, playbackState: Int) -> Bool {
        if isPlaying { return true }
        if playbackState == stateReady || playbackState == stateBuffering { return playWhenReady }
        return false
    }

    static func shouldResumeAfterLifecyclePause(wasPlaybackActive: Bool, isPlaying: Bool, playWhenReady: Bool, playbackState: Int) -> Bool {
        wasPlaybackActive && !isPlaybackActiveForLifecycle(isPlaying: isPlaying, playWhenReady: playWhenReady, playbackState: playbackState)
    }

    static func shouldRememberResumeIntentForBuffering(hasPendingResumeIntent: Bool, isPlaying: Bool, playWhenReady: Bool, playbackState: Int) -> Bool {
        (playbackState == stateBuffering || playbackState == stateIdle) && (hasPendingResumeIntent || isPlaying || playWhenReady)
    }

    static func shouldClearResumeIntentForPlayWhenReadyChange(playWhenReady: Bool, reason: Int) -> Bool {
        if playWhenReady { return false }
        return [reasonUserRequest, reasonAudioFocusLoss, reasonAudioBecomingNoisy, reasonRemote, reasonEndOfMediaItem].contains(reason)
    }

    static func shouldAutoResumeAfterBufferingRecovery(hasPendingResumeIntent: Bool, isPlaying: Bool, playWhenReady: Bool, playbackState: Int, suppressionReason: Int = suppressionReasonNone) -> Bool {
        suppressionReason == suppressionReasonNone && hasPendingResumeIntent && !isPlaying && playbackState == stateReady
    }

    static func shouldRestorePlayerVolumeOnResume(shouldResume: Bool, currentVolume: Float, shouldEnsureAudible: Bool = false) -> Bool {
        currentVolume <= 0 && (shouldResume || shouldEnsureAudible)
    }
}