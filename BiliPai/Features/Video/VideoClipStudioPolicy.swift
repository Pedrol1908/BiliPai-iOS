import Foundation

/// 上游 VideoClipStudioPolicy.kt 的 Swift 对照：视频截取时长范围、导出格式、范围归一化与文件名。
enum VideoClipExportMode: String, CaseIterable {
    case mp4Video, m4aAudio
    var label: String { self == .mp4Video ? "MP4 视频片段" : "M4A 纯音频" }
    var fileExtension: String { self == .mp4Video ? "mp4" : "m4a" }
    var mimeType: String { self == .mp4Video ? "video/mp4" : "audio/mp4" }
}
struct VideoClipRange: Equatable {
    let startMs: Int64
    let endMs: Int64
    var durationMs: Int64 { max(endMs - startMs, 0) }
}

enum VideoClipStudioPolicy {
    static let minClipDurationMs: Int64 = 1000
    static let maxClipDurationMs: Int64 = 60_000
    static let defaultClipDurationMs: Int64 = 15_000

    static func normalizeClipRange(startMs: Int64, endMs: Int64, totalDurationMs: Int64) -> VideoClipRange {
        if totalDurationMs <= 0 { return VideoClipRange(startMs: 0, endMs: 0) }
        let safeStart = min(max(startMs, 0), totalDurationMs)
        let safeEnd = min(max(endMs, safeStart), totalDurationMs)
        let minEnd = min(safeStart + minClipDurationMs, totalDurationMs)
        let maxEnd = min(safeStart + maxClipDurationMs, totalDurationMs)
        let adjustedEnd = min(max(safeEnd, minEnd), maxEnd)
        let adjustedStart: Int64
        if adjustedEnd - safeStart < minClipDurationMs && totalDurationMs >= minClipDurationMs { adjustedStart = max(adjustedEnd - minClipDurationMs, 0) }
        else { adjustedStart = safeStart }
        return VideoClipRange(startMs: adjustedStart, endMs: adjustedEnd)
    }

    static func resolveInitialClipRange(currentPositionMs: Int64, totalDurationMs: Int64) -> VideoClipRange {
        if totalDurationMs <= 0 { return VideoClipRange(startMs: 0, endMs: 0) }
        if totalDurationMs <= minClipDurationMs { return VideoClipRange(startMs: 0, endMs: totalDurationMs) }
        let clampedCurrent = min(max(currentPositionMs, 0), totalDurationMs)
        let desiredSpan = min(defaultClipDurationMs, totalDurationMs)
        let end = min(clampedCurrent + desiredSpan, totalDurationMs)
        let start = max(end - desiredSpan, 0)
        return normalizeClipRange(startMs: start, endMs: end, totalDurationMs: totalDurationMs)
    }

    private static func formatClipTimeTag(_ positionMs: Int64) -> String {
        let totalSec = max(positionMs, 0) / 1000
        return String(format: "%02dm%02ds", totalSec / 60, totalSec % 60)
    }

    static func formatClipTimeLabel(_ positionMs: Int64) -> String {
        let totalSec = max(positionMs, 0) / 1000
        return String(format: "%02d:%02d", totalSec / 60, totalSec % 60)
    }

    static func buildClipOutputDisplayName(videoTitle: String, startMs: Int64, endMs: Int64, mode: VideoClipExportMode) -> String {
        var cleanTitle = videoTitle.replacingOccurrences(of: "[\\\\/:*?\"<>|\\r\\n\\t]+", with: "_", options: .regularExpression)
        cleanTitle = cleanTitle.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        if cleanTitle.count > 32 { cleanTitle = String(cleanTitle.prefix(32)) }
        if cleanTitle.isEmpty { cleanTitle = "BiliPai_Clip" }
        return "\(cleanTitle)_\(formatClipTimeTag(startMs))-\(formatClipTimeTag(endMs)).\(mode.fileExtension)"
    }
}