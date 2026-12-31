import Foundation

/// 上游 VideoAbLoopPolicy.kt 的 Swift 对照：A-B 循环点位/最小跨度判定、回跳条件、摘要与进度比例（播放器绑定由 AVPlayer 层实现）。
private let MIN_AB_LOOP_SPAN_MS: Int64 = 500

struct VideoAbLoopState: Equatable {
    var pointAMs: Int64? = nil
    var pointBMs: Int64? = nil

    var isActive: Bool {
        guard let a = pointAMs, let b = pointBMs else { return false }
        return b - a >= MIN_AB_LOOP_SPAN_MS
    }

    var hasAnyPoint: Bool { pointAMs != nil || pointBMs != nil }

    func shouldLoopBack(currentPositionMs: Int64) -> Bool {
        guard let end = pointBMs else { return false }
        return isActive && currentPositionMs >= end
    }
}

enum VideoAbLoopPolicy {
    private static func clampAbLoopPosition(positionMs: Int64, durationMs: Int64) -> Int64 {
        let safePos = max(positionMs, 0)
        return durationMs > 0 ? min(safePos, durationMs) : safePos
    }

    static func setAbLoopPointA(state: VideoAbLoopState, positionMs: Int64, durationMs: Int64) -> VideoAbLoopState {
        let clamped = clampAbLoopPosition(positionMs: positionMs, durationMs: durationMs)
        let nextB = state.pointBMs.flatMap { $0 - clamped >= MIN_AB_LOOP_SPAN_MS ? $0 : nil }
        return VideoAbLoopState(pointAMs: clamped, pointBMs: nextB)
    }

    static func setAbLoopPointB(state: VideoAbLoopState, positionMs: Int64, durationMs: Int64) -> VideoAbLoopState {
        let clamped = clampAbLoopPosition(positionMs: positionMs, durationMs: durationMs)
        let start = state.pointAMs ?? 0
        if clamped - start >= MIN_AB_LOOP_SPAN_MS { return VideoAbLoopState(pointAMs: start, pointBMs: clamped) }
        if start - clamped >= MIN_AB_LOOP_SPAN_MS { return VideoAbLoopState(pointAMs: clamped, pointBMs: start) }
        return state
    }

    static func formatAbLoopTime(_ positionMs: Int64) -> String {
        let totalSeconds = Int(max(positionMs, 0) / 1000)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 { return String(format: "%d:%02d:%02d", hours, minutes, seconds) }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    static func formatAbLoopSummary(_ state: VideoAbLoopState) -> String {
        if let a = state.pointAMs, let b = state.pointBMs { return formatAbLoopTime(a) + " - " + formatAbLoopTime(b) }
        if let a = state.pointAMs { return "已设 A " + formatAbLoopTime(a) }
        if let b = state.pointBMs { return "已设 B " + formatAbLoopTime(b) }
        return "未开启"
    }

    static func resolveAbLoopProgressFractions(pointAMs: Int64?, pointBMs: Int64?, durationMs: Int64) -> (Float?, Float?) {
        if durationMs <= 0 { return (nil, nil) }
        let start = pointAMs.map { min(max(Float($0) / Float(durationMs), 0), 1) }
        let end = pointBMs.map { min(max(Float($0) / Float(durationMs), 0), 1) }
        return (start, end)
    }
}