import Foundation

/// 上游 DanmakuPlaybackSyncPolicy.kt 的 Swift 对照：弹幕时间偏移/倍速换算、漂移同步节奏、播放状态/seek/前台恢复动作与显式重同步顺序。
private let NORMAL_SYNC_INTERVAL_MS: Int64 = 3_200
private let NORMAL_SPEED_CORRECTION_INTERVAL_TICKS = 6
private let NON_NORMAL_SPEED_CORRECTION_INTERVAL_TICKS = 3
private let HIGH_SPEED_CORRECTION_INTERVAL_TICKS = 9
private let EXPLICIT_SEEK_RESYNC_TOLERANCE_MS: Int64 = 500
private let EXPLICIT_SEEK_RESYNC_WINDOW_MS: Int64 = 1_500
private let MIN_ENGINE_PLAYBACK_SPEED: Float = 0.1
private let MAX_ENGINE_PLAYBACK_SPEED: Float = 4.0
let MIN_DANMAKU_TIME_OFFSET_MS: Int64 = -60_000
let MAX_DANMAKU_TIME_OFFSET_MS: Int64 = 60_000
private let PLAYER_STATE_BUFFERING = 2
private let PLAYER_STATE_READY = 3
private let PLAYER_STATE_ENDED = 4
private let DISCONTINUITY_REASON_SEEK = 0
private let DISCONTINUITY_REASON_SEEK_ADJUSTMENT = 1
private let DISCONTINUITY_REASON_AUTO_TRANSITION = 4

func normalizeDanmakuTimeOffsetMs(_ offsetMs: Int64) -> Int64 {
    min(max(offsetMs, MIN_DANMAKU_TIME_OFFSET_MS), MAX_DANMAKU_TIME_OFFSET_MS)
}

func applyDanmakuTimeOffsetMs(positionMs: Int64, offsetMs: Int64) -> Int64 {
    max(positionMs - offsetMs, 0)
}

func formatDanmakuTimeOffsetLabel(_ offsetMs: Int64) -> String {
    if offsetMs == 0 { return "0.0s" }
    let seconds = Double(abs(offsetMs)) / 1000.0
    let direction = offsetMs > 0 ? "延后" : "提前"
    return String(format: "%@ %.1fs", direction, seconds)
}

enum DanmakuReloadSource: Equatable { case online, local }

func pendingDanmakuReload(previous: DanmakuReloadSource?, cid: Int64, local: Bool, hadDataOrLoad: Bool) -> DanmakuReloadSource? {
    if cid <= 0 { return nil }
    if previous != nil { return previous }
    if !hadDataOrLoad { return nil }
    return local ? .local : .online
}

enum DanmakuSyncAction: Equatable { case none, pauseOnly, softResync, hardResync }

func normalizeDanmakuPlaybackSpeed(_ videoSpeed: Float) -> Float {
    if videoSpeed.isNaN { return 1.0 }
    return min(max(videoSpeed, MIN_ENGINE_PLAYBACK_SPEED), MAX_ENGINE_PLAYBACK_SPEED)
}

func resolveDanmakuEnginePlaySpeedPercent(_ videoSpeed: Float) -> Int {
    max(Int((normalizeDanmakuPlaybackSpeed(videoSpeed) * 100).rounded()), 1)
}

func resolveDanmakuPlaybackAdjustedDurationMillis(baseDurationMs: Int64, videoSpeed: Float) -> Int64 {
    if baseDurationMs <= 0 { return 0 }
    return max(Int64((Double(baseDurationMs) / Double(normalizeDanmakuPlaybackSpeed(videoSpeed))).rounded()), 1)
}

func resolveDanmakuDriftSyncIntervalMs(_ videoSpeed: Float) -> Int64 {
    let normalized = normalizeDanmakuPlaybackSpeed(videoSpeed)
    if normalized >= 1.75 { return 900 }
    if normalized >= 1.25 { return 1_200 }
    if normalized > 1.02 { return 2_000 }
    if normalized <= 0.75 { return 3_000 }
    if normalized < 0.98 { return 3_500 }
    return NORMAL_SYNC_INTERVAL_MS
}

func shouldScheduleDanmakuDriftCorrection(videoSpeed: Float, tickCount: Int) -> Bool {
    if tickCount <= 0 { return false }
    let normalized = normalizeDanmakuPlaybackSpeed(videoSpeed)
    let nearNormal = abs(normalized - 1.0) <= 0.02
    let interval: Int
    if nearNormal { interval = NORMAL_SPEED_CORRECTION_INTERVAL_TICKS }
    else if normalized >= 1.75 { interval = HIGH_SPEED_CORRECTION_INTERVAL_TICKS }
    else { interval = NON_NORMAL_SPEED_CORRECTION_INTERVAL_TICKS }
    return tickCount % interval == 0
}

func resolveDanmakuActionForIsPlayingChange(isPlayerPlaying: Bool, danmakuEnabled: Bool, hasData: Bool) -> DanmakuSyncAction {
    if !isPlayerPlaying { return .pauseOnly }
    return (danmakuEnabled && hasData) ? .softResync : .none
}

func shouldStartDanmakuOnDataReady(isPlaying: Bool, playWhenReady: Bool) -> Bool { isPlaying || playWhenReady }

func resolveDanmakuDataReadyPositionMs(currentPlayerPositionMs: Int64?, requestedPositionMs: Int64) -> Int64 {
    max(currentPlayerPositionMs ?? requestedPositionMs, 0)
}

func shouldReapplyDanmakuTimelineOnAttach(hasCachedList: Bool, pendingTimelineResync: Bool, previousControllerSameAsCurrent: Bool, timelineAlreadySyncedToCurrent: Bool) -> Bool {
    if !hasCachedList { return false }
    if pendingTimelineResync { return true }
    if previousControllerSameAsCurrent && timelineAlreadySyncedToCurrent { return false }
    return true
}

func resolveExplicitSeekStartedPlaybackAfterSyncAction(explicitSeekStartedPlayback: Bool?, action: DanmakuSyncAction) -> Bool? {
    guard let explicitSeekStartedPlayback else { return nil }
    return action == .pauseOnly ? false : explicitSeekStartedPlayback
}

func resolveDanmakuActionForPlaybackState(playbackState: Int, isPlayerPlaying: Bool, danmakuEnabled: Bool, hasData: Bool, resumedFromBuffering: Bool) -> DanmakuSyncAction {
    switch playbackState {
    case PLAYER_STATE_BUFFERING, PLAYER_STATE_ENDED: return .pauseOnly
    case PLAYER_STATE_READY: return (resumedFromBuffering && isPlayerPlaying && danmakuEnabled && hasData) ? .hardResync : .none
    default: return .none
    }
}

func resolveDanmakuActionForPositionDiscontinuity(reason: Int, hasData: Bool, isSameMediaItemRepeatLoop: Bool = false) -> DanmakuSyncAction {
    if !hasData { return .none }
    let isSeek = reason == DISCONTINUITY_REASON_SEEK || reason == DISCONTINUITY_REASON_SEEK_ADJUSTMENT
    let isLoop = reason == DISCONTINUITY_REASON_AUTO_TRANSITION && isSameMediaItemRepeatLoop
    return (isSeek || isLoop) ? .hardResync : .none
}

func resolveDanmakuActionForForegroundRecovery(playWhenReady: Bool, isPlayerPlaying: Bool, playbackState: Int, danmakuEnabled: Bool, hasData: Bool, preserveTimeline: Bool = false, timelineAlreadySynced: Bool = false) -> DanmakuSyncAction {
    if !danmakuEnabled || !hasData { return .none }
    if playbackState == PLAYER_STATE_ENDED { return .pauseOnly }
    if playWhenReady || isPlayerPlaying {
        return (preserveTimeline && timelineAlreadySynced) ? .softResync : .hardResync
    }
    return .none
}

func shouldResyncDanmakuAfterPlayerAttach(danmakuEnabled: Bool, hasData: Bool, hasController: Bool) -> Bool {
    danmakuEnabled && hasData && hasController
}

func resolveDanmakuGuardAction(videoSpeed: Float, tickCount: Int, danmakuEnabled: Bool, isPlaying: Bool, hasData: Bool) -> DanmakuSyncAction {
    if !danmakuEnabled || !isPlaying || !hasData { return .none }
    if !shouldScheduleDanmakuDriftCorrection(videoSpeed: videoSpeed, tickCount: tickCount) { return .none }
    return .softResync
}

func executeExplicitDanmakuResync(pause: () -> Void, clear: () -> Void, setData: () -> Void, start: () -> Void) {
    pause()
    clear()
    setData()
    start()
}

func executeDanmakuSeekScrubStart(pause: () -> Void, clear: () -> Void) {
    pause()
    clear()
}

func shouldSuppressFollowupDanmakuHardResync(positionMs: Int64, explicitSeekPositionMs: Int64?, explicitSeekStartedPlayback: Bool = true, nowElapsedRealtimeMs: Int64, explicitSeekElapsedRealtimeMs: Int64?, positionToleranceMs: Int64 = EXPLICIT_SEEK_RESYNC_TOLERANCE_MS, suppressionWindowMs: Int64 = EXPLICIT_SEEK_RESYNC_WINDOW_MS) -> Bool {
    guard let seekPosition = explicitSeekPositionMs else { return false }
    if !explicitSeekStartedPlayback { return false }
    guard let seekElapsed = explicitSeekElapsedRealtimeMs else { return false }
    if nowElapsedRealtimeMs < seekElapsed { return false }
    if nowElapsedRealtimeMs - seekElapsed > suppressionWindowMs { return false }
    return abs(positionMs - seekPosition) <= positionToleranceMs
}