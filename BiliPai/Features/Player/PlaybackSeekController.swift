import Foundation

/// 上游 PlaybackSeekController.kt 的 Swift 对照：拖动中/待落位 seek 会话状态、进度锁定超时、过期交互取消与恢复尝试判定。
private let DEFAULT_PLAYBACK_SEEK_PENDING_TOLERANCE_MS: Int64 = 500
private let STALE_SEEK_INTERACTION_TIMEOUT_MS: Int64 = 5_000
private let STALE_SEEK_INTERACTION_DRIFT_MS: Int64 = 3_000
private let PENDING_SEEK_LOCK_TIMEOUT_MS: Int64 = 2_000
let SEEK_PLAYBACK_RECOVERY_DELAY_MS: Int64 = 450
private let PLAYER_STATE_IDLE = 1
private let PLAYER_STATE_BUFFERING = 2
private let PLAYER_STATE_READY = 3

struct PlaybackSeekSessionState: Equatable {
    var playbackPositionMs: Int64 = 0
    var sliderPositionMs: Int64 = 0
    var isSliderMoving: Bool = false
    var pendingSeekPositionMs: Int64? = nil
    var pendingSeekOriginPositionMs: Int64? = nil
    var shouldResumePlayback: Bool? = nil
    var sliderInteractionUpdatedAtMs: Int64 = 0
    var pendingSeekCreatedAtMs: Int64 = 0
}

struct PlaybackSeekSessionCommitResult: Equatable {
    let state: PlaybackSeekSessionState
    let committedPositionMs: Int64
    let shouldResumePlayback: Bool?
}

private func currentMonotonicMs() -> Int64 { Int64(ProcessInfo.processInfo.systemUptime * 1000) }

private func shouldResumePlaybackAfterUserSeek(playWhenReadyBeforeSeek: Bool, playbackStateBeforeSeek: Int) -> Bool {
    playWhenReadyBeforeSeek && (playbackStateBeforeSeek == PLAYER_STATE_READY || playbackStateBeforeSeek == PLAYER_STATE_BUFFERING)
}

func syncPlaybackSeekSession(state: PlaybackSeekSessionState, playbackPositionMs: Int64, toleranceMs: Int64 = DEFAULT_PLAYBACK_SEEK_PENDING_TOLERANCE_MS, hasPlaybackResumedAfterPendingSeek: Bool = true, nowMs: Int64 = currentMonotonicMs(), playbackEnded: Bool = false) -> PlaybackSeekSessionState {
    let safePosition = max(playbackPositionMs, 0)
    if playbackEnded && !state.isSliderMoving { return expirePendingPlaybackSeek(state: state, playbackPositionMs: safePosition) }
    var synced = state
    synced.playbackPositionMs = safePosition
    if synced.isSliderMoving {
        if shouldCancelStaleSeekInteraction(state: synced, playbackPositionMs: safePosition, hasPlaybackResumedAfterPendingSeek: hasPlaybackResumedAfterPendingSeek, nowMs: nowMs) {
            return cancelPlaybackSeekInteraction(state: synced)
        }
        return synced
    }
    if shouldHoldPendingSeekPosition(playerPositionMs: safePosition, pendingSeekPositionMs: synced.pendingSeekPositionMs, pendingSeekOriginPositionMs: synced.pendingSeekOriginPositionMs, toleranceMs: toleranceMs, pendingSeekCreatedAtMs: synced.pendingSeekCreatedAtMs, nowMs: nowMs) { return synced }
    if shouldKeepPendingSeekUntilPlaybackResumes(state: synced, hasPlaybackResumedAfterPendingSeek: hasPlaybackResumedAfterPendingSeek) { return synced }
    synced.sliderPositionMs = safePosition
    synced.pendingSeekPositionMs = nil
    synced.pendingSeekOriginPositionMs = nil
    synced.shouldResumePlayback = nil
    return synced
}

func startPlaybackSeekInteraction(state: PlaybackSeekSessionState, positionMs: Int64? = nil, shouldResumePlayback: Bool? = nil, nowMs: Int64 = currentMonotonicMs()) -> PlaybackSeekSessionState {
    let safePosition = max(positionMs ?? state.sliderPositionMs, 0)
    var next = state
    next.sliderPositionMs = safePosition
    next.isSliderMoving = true
    next.pendingSeekPositionMs = nil
    next.pendingSeekOriginPositionMs = nil
    next.shouldResumePlayback = shouldResumePlayback ?? state.shouldResumePlayback
    next.sliderInteractionUpdatedAtMs = nowMs
    return next
}

func startPlaybackSeekInteraction(state: PlaybackSeekSessionState, playWhenReadyBeforeSeek: Bool, playbackStateBeforeSeek: Int, positionMs: Int64? = nil, nowMs: Int64 = currentMonotonicMs()) -> PlaybackSeekSessionState {
    startPlaybackSeekInteraction(state: state, positionMs: positionMs, shouldResumePlayback: shouldResumePlaybackAfterUserSeek(playWhenReadyBeforeSeek: playWhenReadyBeforeSeek, playbackStateBeforeSeek: playbackStateBeforeSeek), nowMs: nowMs)
}

func updatePlaybackSeekInteraction(state: PlaybackSeekSessionState, positionMs: Int64, nowMs: Int64 = currentMonotonicMs()) -> PlaybackSeekSessionState {
    var next = state
    next.sliderPositionMs = max(positionMs, 0)
    next.isSliderMoving = true
    next.sliderInteractionUpdatedAtMs = nowMs
    return next
}

func finishPlaybackSeekInteraction(state: PlaybackSeekSessionState, nowMs: Int64 = currentMonotonicMs()) -> PlaybackSeekSessionCommitResult {
    let committed = max(state.sliderPositionMs, 0)
    var next = state
    next.sliderPositionMs = committed
    next.isSliderMoving = false
    next.pendingSeekPositionMs = committed
    next.pendingSeekOriginPositionMs = max(state.playbackPositionMs, 0)
    next.sliderInteractionUpdatedAtMs = nowMs
    next.pendingSeekCreatedAtMs = nowMs
    return PlaybackSeekSessionCommitResult(state: next, committedPositionMs: committed, shouldResumePlayback: state.shouldResumePlayback)
}

func expirePendingPlaybackSeek(state: PlaybackSeekSessionState, playbackPositionMs: Int64) -> PlaybackSeekSessionState {
    var next = state
    let safe = max(playbackPositionMs, 0)
    next.playbackPositionMs = safe
    next.sliderPositionMs = safe
    next.pendingSeekPositionMs = nil
    next.pendingSeekOriginPositionMs = nil
    next.shouldResumePlayback = nil
    next.sliderInteractionUpdatedAtMs = 0
    return next
}

func commitPlaybackSeekInteraction(state: PlaybackSeekSessionState, playWhenReadyBeforeSeek: Bool, playbackStateBeforeSeek: Int, positionMs: Int64) -> PlaybackSeekSessionCommitResult {
    finishPlaybackSeekInteraction(state: startPlaybackSeekInteraction(state: state, playWhenReadyBeforeSeek: playWhenReadyBeforeSeek, playbackStateBeforeSeek: playbackStateBeforeSeek, positionMs: positionMs))
}

func cancelPlaybackSeekInteraction(state: PlaybackSeekSessionState) -> PlaybackSeekSessionState {
    var next = state
    let restored = max(state.playbackPositionMs, 0)
    next.sliderPositionMs = restored
    next.isSliderMoving = false
    next.pendingSeekPositionMs = nil
    next.pendingSeekOriginPositionMs = nil
    next.shouldResumePlayback = nil
    next.sliderInteractionUpdatedAtMs = 0
    return next
}

func resetPlaybackSeekSessionForActivePlayback(state: PlaybackSeekSessionState, playbackPositionMs: Int64) -> PlaybackSeekSessionState {
    var next = state
    let safe = max(playbackPositionMs, 0)
    next.playbackPositionMs = safe
    next.sliderPositionMs = safe
    next.isSliderMoving = false
    next.pendingSeekPositionMs = nil
    next.pendingSeekOriginPositionMs = nil
    next.shouldResumePlayback = nil
    next.sliderInteractionUpdatedAtMs = 0
    return next
}

func shouldUsePlaybackSeekSessionPosition(state: PlaybackSeekSessionState, toleranceMs: Int64 = DEFAULT_PLAYBACK_SEEK_PENDING_TOLERANCE_MS) -> Bool {
    if state.isSliderMoving { return true }
    return shouldHoldPendingSeekPosition(playerPositionMs: state.playbackPositionMs, pendingSeekPositionMs: state.pendingSeekPositionMs, pendingSeekOriginPositionMs: state.pendingSeekOriginPositionMs, toleranceMs: toleranceMs, pendingSeekCreatedAtMs: state.pendingSeekCreatedAtMs)
}

func shouldAttemptPlaybackRecoveryAfterSeek(state: PlaybackSeekSessionState, playWhenReady: Bool, isPlaying: Bool, playbackState: Int) -> Bool {
    state.pendingSeekPositionMs != nil && state.shouldResumePlayback == true && playWhenReady && !isPlaying && (playbackState == PLAYER_STATE_BUFFERING || playbackState == PLAYER_STATE_READY || playbackState == PLAYER_STATE_IDLE)
}

private func shouldHoldPendingSeekPosition(playerPositionMs: Int64, pendingSeekPositionMs: Int64?, pendingSeekOriginPositionMs: Int64?, toleranceMs: Int64, pendingSeekCreatedAtMs: Int64 = 0, nowMs: Int64 = currentMonotonicMs()) -> Bool {
    guard let target = pendingSeekPositionMs else { return false }
    if pendingSeekCreatedAtMs > 0 && nowMs - pendingSeekCreatedAtMs >= PENDING_SEEK_LOCK_TIMEOUT_MS { return false }
    if !PlaybackTransitionPolicy.shouldHoldPlaybackTransitionPosition(playerPositionMs: playerPositionMs, transitionPositionMs: target, toleranceMs: toleranceMs) { return false }
    guard let origin = pendingSeekOriginPositionMs else { return true }
    if target > origin { return playerPositionMs < target - toleranceMs }
    if target < origin { return playerPositionMs > target + toleranceMs }
    return false
}

private func shouldKeepPendingSeekUntilPlaybackResumes(state: PlaybackSeekSessionState, hasPlaybackResumedAfterPendingSeek: Bool) -> Bool {
    state.pendingSeekPositionMs != nil && state.shouldResumePlayback == true && !hasPlaybackResumedAfterPendingSeek
}

private func shouldCancelStaleSeekInteraction(state: PlaybackSeekSessionState, playbackPositionMs: Int64, hasPlaybackResumedAfterPendingSeek: Bool, nowMs: Int64, timeoutMs: Int64 = STALE_SEEK_INTERACTION_TIMEOUT_MS, driftMs: Int64 = STALE_SEEK_INTERACTION_DRIFT_MS) -> Bool {
    if !state.isSliderMoving || !hasPlaybackResumedAfterPendingSeek { return false }
    let updatedAt = state.sliderInteractionUpdatedAtMs
    if updatedAt <= 0 || nowMs < updatedAt { return false }
    let idleMs = nowMs - updatedAt
    let drift = abs(playbackPositionMs - state.sliderPositionMs)
    return idleMs >= timeoutMs && drift >= driftMs
}

func shouldShowPlaybackRecoveryUiAfterSeek(state: PlaybackSeekSessionState, playWhenReady: Bool, isPlaying: Bool, playbackState: Int) -> Bool {
    state.pendingSeekPositionMs != nil && state.shouldResumePlayback == true && playWhenReady && !isPlaying && (playbackState == PLAYER_STATE_BUFFERING || playbackState == PLAYER_STATE_READY)
}