import Foundation

/// 上游 PlaybackLifecycleCoordinator.kt 的 Swift 对照：多窗口生命周期事件转发、暂停/恢复决策与页面级返回播放状态。
enum PlaybackLifecycleEvent: Equatable { case onCreate, onStart, onResume, onPause, onStop, onDestroy, other }

final class PlaybackWindowLifecycle {
    private var pauseDeferred = false
    private var pauseDelivered = false

    func playbackEvent(event: PlaybackLifecycleEvent, isInMultiWindow: Bool) -> PlaybackLifecycleEvent? {
        switch event {
        case .onPause:
            pauseDeferred = isInMultiWindow
            if pauseDeferred { return nil }
            pauseDelivered = true
            return event
        case .onStop:
            if pauseDeferred {
                pauseDeferred = false
                pauseDelivered = true
                return .onPause
            }
            return event
        case .onStart:
            pauseDeferred = isInMultiWindow
            if pauseDelivered && isInMultiWindow {
                pauseDelivered = false
                return .onResume
            }
            return event
        case .onResume:
            pauseDeferred = false
            pauseDelivered = false
            return event
        default:
            return event
        }
    }
}

struct PlaybackPauseDecision: Equatable {
    let shouldContinuePlayback: Bool
    let shouldPausePlayback: Bool
    let shouldMarkBackgroundAudioSession: Bool
    let shouldPersistTransientResumeIntent: Bool
    var shouldRefreshForegroundBinding: Bool = false
}

struct PlaybackResumeDecision: Equatable {
    let shouldResumePlayback: Bool
    let shouldRestoreVolume: Bool
}

enum PlaybackPauseOwner: Int {
    case lifecycle = 1
    case navigation = 2

    var mask: Int { rawValue }
}

/// Page-owned intent survives player recreation; automatic pauses must not overwrite it.
final class PlaybackReturnState {
    private var bvid = ""
    private var cid: Int64 = 0
    private var playWhenReady: Bool? = nil
    private var pauseOwners = 0

    private func matchesMedia(_ bvid: String, _ cid: Int64) -> Bool {
        self.bvid == bvid && (self.cid <= 0 || cid <= 0 || self.cid == cid)
    }

    func recordPlaybackIntent(bvid: String, cid: Int64, playing: Bool) {
        if pauseOwners == 0 && matchesMedia(bvid, cid) { playWhenReady = playing }
    }

    func suspend(bvid: String, cid: Int64, playing: Bool, owner: PlaybackPauseOwner) -> Bool {
        if pauseOwners == 0 || !matchesMedia(bvid, cid) {
            self.bvid = bvid
            self.cid = cid
            playWhenReady = playing
        }
        pauseOwners = pauseOwners | owner.mask
        return playWhenReady == true
    }

    func resume(owner: PlaybackPauseOwner) {
        pauseOwners = pauseOwners & (~owner.mask)
    }

    func resolveAutoPlay(bvid: String, cid: Int64, initialPreference: Bool) -> Bool {
        if matchesMedia(bvid, cid) { return playWhenReady ?? initialPreference }
        return initialPreference
    }
}

enum PlaybackLifecycleCoordinator {
    static func resolveShouldContinuePlaybackDuringPause(isMiniMode: Bool, isPip: Bool, isInAudioMode: Bool = false, isBackgroundAudio: Bool, wasPlaybackActive: Bool) -> Bool {
        if isMiniMode || isPip || isInAudioMode { return true }
        return isBackgroundAudio
    }

    static func resolvePlaybackPauseDecision(isMiniMode: Bool, isPip: Bool, isInAudioMode: Bool = false, isBackgroundAudio: Bool, wasPlaybackActive: Bool, hasRecentUserLeaveHint: Bool, isLeavingByNavigation: Bool = false) -> PlaybackPauseDecision {
        let shouldContinue = resolveShouldContinuePlaybackDuringPause(isMiniMode: isMiniMode, isPip: isPip, isInAudioMode: isInAudioMode, isBackgroundAudio: isBackgroundAudio, wasPlaybackActive: wasPlaybackActive)
        return PlaybackPauseDecision(
            shouldContinuePlayback: shouldContinue,
            shouldPausePlayback: !shouldContinue,
            shouldMarkBackgroundAudioSession: isBackgroundAudio && hasRecentUserLeaveHint,
            shouldPersistTransientResumeIntent: wasPlaybackActive && !shouldContinue && !isLeavingByNavigation,
            shouldRefreshForegroundBinding: shouldContinue && wasPlaybackActive && (isBackgroundAudio || isInAudioMode)
        )
    }

    static func resolvePlaybackResumeDecision(wasPlaybackActive: Bool, hasTransientResumeIntent: Bool, hasForegroundResumeIntent: Bool = false, isPlaying: Bool, playWhenReady: Bool, playbackState: Int, currentVolume: Float, shouldEnsureAudibleOnForeground: Bool, isLeavingByNavigation: Bool) -> PlaybackResumeDecision {
        if isLeavingByNavigation { return PlaybackResumeDecision(shouldResumePlayback: false, shouldRestoreVolume: false) }
        let shouldResume = hasTransientResumeIntent || hasForegroundResumeIntent || shouldKickPlaybackOnForegroundResume(playWhenReady: playWhenReady, isPlaying: isPlaying, playbackState: playbackState, shouldEnsureAudibleOnForeground: shouldEnsureAudibleOnForeground) || PlayerLifecyclePlaybackPolicy.shouldResumeAfterLifecyclePause(wasPlaybackActive: wasPlaybackActive, isPlaying: isPlaying, playWhenReady: playWhenReady, playbackState: playbackState)
        return PlaybackResumeDecision(shouldResumePlayback: shouldResume, shouldRestoreVolume: PlayerLifecyclePlaybackPolicy.shouldRestorePlayerVolumeOnResume(shouldResume: shouldResume, currentVolume: currentVolume, shouldEnsureAudible: shouldEnsureAudibleOnForeground))
    }

    static func shouldKickPlaybackOnForegroundResume(playWhenReady: Bool, isPlaying: Bool, playbackState: Int, shouldEnsureAudibleOnForeground: Bool) -> Bool {
        shouldEnsureAudibleOnForeground && playWhenReady && !isPlaying && (playbackState == PlayerLifecyclePlaybackPolicy.stateBuffering || playbackState == PlayerLifecyclePlaybackPolicy.stateReady)
    }
}