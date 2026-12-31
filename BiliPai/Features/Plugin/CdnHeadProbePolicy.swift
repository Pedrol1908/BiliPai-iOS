import Foundation

/// 上游 CdnHeadProbePolicy.kt 的 Swift 对照：CDN 首包探测超时与剩余预算。
enum CdnHeadProbePolicy {
    static func resolveFallbackProbeTimeoutMs(medianFirstByteMs: Int64) -> Int64 {
        if medianFirstByteMs <= 0 { return 2000 }
        return max(1200, min(medianFirstByteMs * 5, 3000))
    }

    static func remainingCdnHeadProbeMs(elapsedMs: Int64, medianFirstByteMs: Int64, receiving: Bool) -> Int64 {
        let budget: Int64 = receiving ? 6000 : resolveFallbackProbeTimeoutMs(medianFirstByteMs: medianFirstByteMs)
        return max(budget - elapsedMs, 0)
    }
}