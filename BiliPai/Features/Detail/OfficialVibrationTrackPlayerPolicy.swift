import Foundation

/// 上游 video/haptics/OfficialVibrationTrackPlayer.kt 的 Swift 对照：官方振动轨道播放（28ms 同步轮询 / 180ms 空闲轮询、18ms 瞬态事件、会话语义缓存、后台暂停与取消透传）。
let OFFICIAL_VIBRATION_SYNC_POLL_INTERVAL_MS: Int64 = 28
let OFFICIAL_VIBRATION_IDLE_POLL_INTERVAL_MS: Int64 = 180
let OFFICIAL_VIBRATION_TRANSIENT_DURATION_MS: Int64 = 18

struct OfficialVibrationTrackPlayerSpec: Equatable {
    var playing: Bool
    var positionMs: Int64
    var syncPollIntervalMs: Int64
    var idlePollIntervalMs: Int64 = OFFICIAL_VIBRATION_IDLE_POLL_INTERVAL_MS
    var transientDurationMs: Int64 = OFFICIAL_VIBRATION_TRANSIENT_DURATION_MS
    var foregroundActive: Bool
    var cachedForSession: Bool = true
}

func resolveOfficialVibrationTrackPlayerSpec(playing: Bool, foregroundActive: Bool, trackLoaded: Bool, positionMs: Int64) -> OfficialVibrationTrackPlayerSpec {
    let active = playing && foregroundActive && trackLoaded
    return OfficialVibrationTrackPlayerSpec(playing: active, positionMs: max(positionMs, 0), syncPollIntervalMs: active ? OFFICIAL_VIBRATION_SYNC_POLL_INTERVAL_MS : OFFICIAL_VIBRATION_IDLE_POLL_INTERVAL_MS, foregroundActive: foregroundActive)
}

func shouldEmitVibrationEventAt(positionMs: Int64, eventMs: Int64, tolerance: Int64 = 14) -> Bool {
    abs(positionMs - eventMs) <= max(tolerance, 0)
}

func shouldPropagateOfficialVibrationCancellation() -> Bool { true }