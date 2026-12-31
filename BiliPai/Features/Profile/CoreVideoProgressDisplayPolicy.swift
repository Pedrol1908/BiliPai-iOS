import Foundation

/// 上游 core-data VideoProgressDisplayPolicy.kt 的共享进度模型/归一化（供列表与首页卡片共用）。
struct VideoProgressDisplayState: Equatable {
    let progressSec: Int
    let progressFraction: Float
    let showProgressBar: Bool
}

enum CoreVideoProgressDisplayPolicy {
    private static let completedProgressThreshold: Float = 0.95

    private static func isCompletedProgress(progressSec: Int, durationSec: Int) -> Bool {
        if durationSec <= 0 { return false }
        return progressSec >= max(Int(Float(durationSec) * completedProgressThreshold), 1)
    }

    private static func normalizeServerProgressSec(progressSec: Int, durationSec: Int, viewAt: Int64) -> Int {
        if progressSec == -1 { return viewAt > 0 ? -1 : 0 }
        if durationSec <= 0 { return max(progressSec, 0) }
        if progressSec <= 0 { return max(progressSec, 0) }
        let clamped = min(progressSec, durationSec)
        return isCompletedProgress(progressSec: clamped, durationSec: durationSec) ? -1 : clamped
    }

    private static func normalizeLocalProgressSec(localPositionMs: Int64, durationSec: Int) -> Int {
        if durationSec <= 0 { return 0 }
        let localSec = Int(localPositionMs / 1000)
        if localSec <= 0 { return 0 }
        let clamped = min(localSec, durationSec)
        return isCompletedProgress(progressSec: clamped, durationSec: durationSec) ? -1 : clamped
    }

    static func resolveVideoDisplayProgressState(serverProgressSec: Int, durationSec: Int, localPositionMs: Int64 = 0, viewAt: Int64 = 0) -> VideoProgressDisplayState {
        let normalizedServer = normalizeServerProgressSec(progressSec: serverProgressSec, durationSec: durationSec, viewAt: viewAt)
        let normalizedLocal = normalizeLocalProgressSec(localPositionMs: localPositionMs, durationSec: durationSec)
        let resolvedProgress: Int
        if viewAt > 0 { resolvedProgress = normalizedServer }
        else if normalizedServer == -1 || normalizedLocal == -1 { resolvedProgress = -1 }
        else { resolvedProgress = max(max(normalizedServer, 0), max(normalizedLocal, 0)) }
        let progressFraction: Float
        if durationSec <= 0 { progressFraction = 0 }
        else if resolvedProgress == -1 { progressFraction = 1 }
        else if resolvedProgress <= 0 { progressFraction = 0 }
        else { progressFraction = min(max(Float(resolvedProgress) / Float(durationSec), 0), 1) }
        let showProgressBar = durationSec > 0 && (resolvedProgress == -1 || resolvedProgress > 0)
        return VideoProgressDisplayState(progressSec: resolvedProgress, progressFraction: progressFraction, showProgressBar: showProgressBar)
    }

    private static func formatDuration(_ seconds: Int) -> String {
        let safe = max(seconds, 0)
        let hours = safe / 3600
        let minutes = (safe % 3600) / 60
        let secs = safe % 60
        if hours > 0 { return String(format: "%d:%02d:%02d", hours, minutes, secs) }
        return String(format: "%02d:%02d", minutes, secs)
    }

    static func resolveHistoryProgressLabel(progress: Int, duration: Int) -> String {
        if progress == -1 { return "已看完" }
        if duration <= 0 { return "已看" }
        if progress <= 0 { return formatDuration(duration) }
        return formatDuration(progress) + "/" + formatDuration(duration)
    }
}