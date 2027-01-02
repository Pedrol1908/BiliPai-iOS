import Foundation

/// 上游 cast/SsdpCastClient.kt 的 Swift 对照：SSDP/DLNA 投屏（前台 1s/后台 5s 轮询、30s 无传输无进度判结束、预准备 STOPPED 需连续 2 次采样、NO_MEDIA_PRESENT 直接计数）。
let FOREGROUND_CAST_POLL_INTERVAL_MS: Int64 = 1_000
let BACKGROUND_CAST_POLL_INTERVAL_MS: Int64 = 5_000
let CAST_RECEIVER_TIMEOUT_MS: Int64 = 30_000

func resolveCastPlaybackPollIntervalMs(isInBackground: Bool) -> Int64 {
    isInBackground ? BACKGROUND_CAST_POLL_INTERVAL_MS : FOREGROUND_CAST_POLL_INTERVAL_MS
}

struct CastTransportMonitorSpec: Equatable {
    var started: Bool = false
    var stoppedSamples: Int = 0
    var unavailableSinceMs: Int64? = nil

    mutating func ended(transport: String?, hasPosition: Bool, nowMs: Int64) -> Bool {
        if (transport ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !hasPosition {
            let since = unavailableSinceMs ?? nowMs
            unavailableSinceMs = since
            return nowMs - since >= CAST_RECEIVER_TIMEOUT_MS
        }
        unavailableSinceMs = nil
        if transport == "PLAYING" || transport == "PAUSED_PLAYBACK" { started = true }
        if transport == "NO_MEDIA_PRESENT" || (started && transport == "STOPPED") {
            stoppedSamples += 1
        } else {
            stoppedSamples = 0
        }
        return stoppedSamples >= 2
    }
}