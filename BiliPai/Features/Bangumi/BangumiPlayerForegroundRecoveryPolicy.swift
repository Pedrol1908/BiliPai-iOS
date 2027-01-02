import Foundation

/// 上游 bangumi/ui/player/BangumiPlayerForegroundRecovery.kt 的 Swift 对照：番剧播放器回前台恢复（延迟后重建 Surface、超时判定、尝试次数与播放位置保持）。
let FOREGROUND_SURFACE_RECOVERY_DELAY_MS: Int64 = 120
let FOREGROUND_SURFACE_RECOVERY_TIMEOUT_MS: Int64 = 1500

struct BangumiPlayerForegroundRecoverySpec: Equatable {
    var needsRecovery: Bool
    var attempts: Int
    var delayMs: Int64 = FOREGROUND_SURFACE_RECOVERY_DELAY_MS
    var timeoutMs: Int64 = FOREGROUND_SURFACE_RECOVERY_TIMEOUT_MS
    var keepsPlaybackPosition: Bool = true
    var recovered: Bool
    var timedOut: Bool
}

func resolveBangumiPlayerForegroundRecoverySpec(foregroundResumed: Bool, surfaceValid: Bool, attempts: Int, elapsedMs: Int64) -> BangumiPlayerForegroundRecoverySpec {
    let needs = foregroundResumed && !surfaceValid
    return BangumiPlayerForegroundRecoverySpec(needsRecovery: needs, attempts: max(attempts, 0), recovered: foregroundResumed && surfaceValid, timedOut: needs && elapsedMs >= FOREGROUND_SURFACE_RECOVERY_TIMEOUT_MS)
}

func shouldContinueBangumiForegroundRecovery(needsRecovery: Bool, attempts: Int, maxAttempts: Int = 3) -> Bool { needsRecovery && attempts < maxAttempts }