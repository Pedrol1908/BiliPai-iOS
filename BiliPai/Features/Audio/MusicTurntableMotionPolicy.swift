import Foundation

/// 上游 MusicTurntableMotionPolicy.kt 的 Swift 对照：黑胶唱针角度、搓盘进度增量与离散刻度提示。
enum MusicTurntableMotionPolicy {
    static let tonearmPlayingAngleDeg: Float = -4
    static let tonearmRestingAngleDeg: Float = -28
    static let scrubMsPerDp: Float = 140
    static let scrubTickStepMs: Int64 = 2000
    static let scrubMaxDeltaMs: Int64 = 60_000

    static func resolveTonearmAngleDeg(isPlaying: Bool, isScrubbing: Bool) -> Float {
        isPlaying && !isScrubbing ? tonearmPlayingAngleDeg : tonearmRestingAngleDeg
    }

    static func resolveScrubDeltaMs(totalDragDp: Float) -> Int64 {
        let raw = (totalDragDp * scrubMsPerDp).rounded()
        return min(max(Int64(raw), -scrubMaxDeltaMs), scrubMaxDeltaMs)
    }

    static func resolveScrubTickStep(accumulatedDeltaMs: Int64, lastStep: Int64, stepMs: Int64 = scrubTickStepMs) -> Int64? {
        if stepMs <= 0 { return nil }
        let current = accumulatedDeltaMs / stepMs
        return current != lastStep ? current : nil
    }

    static func formatScrubBadge(deltaMs: Int64) -> String {
        let seconds = deltaMs / 1000
        if seconds > 0 { return "+\(seconds)s" }
        if seconds < 0 { return "-\(abs(seconds))s" }
        return "0s"
    }
}