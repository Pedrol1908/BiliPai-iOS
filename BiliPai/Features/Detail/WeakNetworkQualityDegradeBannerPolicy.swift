import Foundation

/// 上游 video/ui/overlay/WeakNetworkQualityDegradeBanner.kt 的 Swift 对照：弱网降级提示（单次 7.5s/45s 窗口 3 次 4.5s 阈值、2.5s 欠载缓冲、8s 恢复自动消失与多重抑制条件）。
let WEAK_NETWORK_DEGRADE_SINGLE_STALL_MS: Int64 = 7_500
let WEAK_NETWORK_DEGRADE_REBUFFER_WINDOW_MS: Int64 = 45_000
let WEAK_NETWORK_DEGRADE_REBUFFER_COUNT_THRESHOLD = 3
let WEAK_NETWORK_DEGRADE_REBUFFER_MIN_TOTAL_DURATION_MS: Int64 = 4_500
let WEAK_NETWORK_STALL_COALESCE_GAP_MS: Int64 = 1_500
let WEAK_NETWORK_SEEK_GRACE_MS: Int64 = 1_800
let WEAK_NETWORK_RECONFIGURE_GRACE_MS: Int64 = 1_500
let WEAK_NETWORK_UNDERRUN_BUFFER_AHEAD_MS: Int64 = 2_500
let WEAK_NETWORK_AUTO_DISMISS_RECOVERY_MS: Int64 = 8_000

func isNetworkUnderrunBufferSpec(bufferedAheadMs: Int64?, underrunThresholdMs: Int64 = WEAK_NETWORK_UNDERRUN_BUFFER_AHEAD_MS) -> Bool {
    guard let ahead = bufferedAheadMs else { return true }
    return ahead <= underrunThresholdMs
}

func resolveWeakNetworkSeekSuppressionSpec(playbackState: Int, externallySuppressed: Bool) -> Bool {
    externallySuppressed || playbackState == 2
}

struct WeakNetworkDegradeBannerStateSpec: Equatable {
    var message: String
    var lowerQualityTargetId: Int?
    var secondaryActionLabel: String?
}

func resolveWeakNetworkDegradeBannerStateSpec(warningMessage: String, currentQuality: Int, qualityIds: [Int], switchableQualityIds: [Int], secondaryActionLabel: String?, isScreenLocked: Bool, suppressTransientOverlays: Bool, suppressedByHigherPriorityBanner: Bool, dismissed: Bool, lowerQualityTargetId: Int?) -> WeakNetworkDegradeBannerStateSpec? {
    if dismissed || isScreenLocked || suppressTransientOverlays || suppressedByHigherPriorityBanner { return nil }
    if warningMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    let secondary = secondaryActionLabel?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if lowerQualityTargetId == nil && secondary.isEmpty { return nil }
    return WeakNetworkDegradeBannerStateSpec(message: warningMessage, lowerQualityTargetId: lowerQualityTargetId, secondaryActionLabel: secondary.isEmpty ? nil : secondary)
}

func resolveWeakNetworkLowerQualityTargetSpec(currentQuality: Int, qualityIds: [Int], switchableQualityIds: [Int]) -> Int? {
    guard let currentIndex = qualityIds.firstIndex(of: currentQuality) else { return nil }
    let lower = qualityIds[(currentIndex + 1)...].first(where: { switchableQualityIds.contains($0) || switchableQualityIds.isEmpty })
    return lower
}

func shouldAutoDismissWeakNetworkBannerSpec(lastStallAtMs: Int64, nowMs: Int64, bufferedAheadMs: Int64?) -> Bool {
    guard let ahead = bufferedAheadMs, ahead > WEAK_NETWORK_UNDERRUN_BUFFER_AHEAD_MS else { return false }
    return nowMs - lastStallAtMs >= WEAK_NETWORK_AUTO_DISMISS_RECOVERY_MS
}