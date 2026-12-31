import Foundation

/// 上游 LyricsHighlightPolicy.kt 的 Swift 对照：歌词高亮进度与逐字 alpha 插值。
enum LyricsHighlightPolicy {
    static let inactiveAlpha: Float = 0.38
    static let activeAlpha: Float = 1

    static func resolveSpanHighlightProgress(startTimeMs: Int64, endTimeMs: Int64, positionMs: Int64) -> Float {
        let duration = endTimeMs - startTimeMs
        if duration <= 0 { return positionMs >= startTimeMs ? 1 : 0 }
        return min(max(Float(positionMs - startTimeMs) / Float(duration), 0), 1)
    }

    static func resolveLineSweepProgress(startTimeMs: Int64, endTimeMs: Int64, positionMs: Int64) -> Float {
        resolveSpanHighlightProgress(startTimeMs: startTimeMs, endTimeMs: endTimeMs, positionMs: positionMs)
    }

    static func resolveCharHighlightAlpha(charIndex: Int, charCount: Int, progress: Float, inactiveAlpha: Float = inactiveAlpha, activeAlpha: Float = activeAlpha) -> Float {
        if charCount <= 0 { return inactiveAlpha }
        let charProgress = min(max(min(max(progress, 0), 1) * Float(charCount) - Float(charIndex), 0), 1)
        return inactiveAlpha + (activeAlpha - inactiveAlpha) * charProgress
    }
}