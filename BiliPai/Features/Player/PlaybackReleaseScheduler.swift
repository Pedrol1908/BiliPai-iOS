import Foundation

/// 上游 PlaybackReleaseScheduler.kt 的 Swift 对照：播放器释放前的静默窗口/交互忙碌上限与下次检查延迟计算。
let RELEASE_QUIET_WINDOW_MS: Int64 = 120
let MAX_RELEASE_DELAY_MS: Int64 = 600
let MAX_BUSY_RELEASE_DELAY_MS: Int64 = 1_500

func resolvePlaybackReleaseNextDelayMs(elapsedSinceStartMs: Int64, elapsedSinceLastDrawMs: Int64, interactionBusy: Bool, quietWindowMs: Int64 = RELEASE_QUIET_WINDOW_MS, maxIdleDelayMs: Int64 = MAX_RELEASE_DELAY_MS, maxBusyDelayMs: Int64 = MAX_BUSY_RELEASE_DELAY_MS) -> Int64 {
    let ceilingMs = interactionBusy ? maxBusyDelayMs : maxIdleDelayMs
    let remainingToCeiling = ceilingMs - elapsedSinceStartMs
    if remainingToCeiling <= 0 { return 0 }
    if interactionBusy { return min(quietWindowMs, remainingToCeiling) }
    let remainingQuiet = quietWindowMs - elapsedSinceLastDrawMs
    if remainingQuiet > 0 { return min(remainingQuiet, remainingToCeiling) }
    return 0
}