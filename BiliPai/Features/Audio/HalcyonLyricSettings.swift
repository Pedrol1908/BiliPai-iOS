import Foundation

/// 上游 HalcyonLyricSettings.kt 的 Swift 对照：Halcyon 风格歌词/播放器默认值常量。
enum HalcyonLyricSettings {
    static let appleMusicLyricsSustainThresholdMs = 1200
    static let playerAppleFlowSpeed = 10
    static let lyricPauseCurrentOnly = true
    static let lyricNonCurrentBlurPercent = 70
    static let lyricWordSeekEnabled = false
    static let lyricTouchFeedbackEnabled = false
    static let lyricPronunciationBelow = false
    static let appleMusicLyricsFullTrailBreath = false
    static let lyricHDRHighlightEnabled = false
    static let lyricRainbowEnabled = false
    static let primaryTextSizeSp: Float = 32
    static let secondaryTextSizeSp: Float = 16
    static let lyricFontWeight = 800
    static let playerPositionBackwardDriftToleranceMs: Int64 = 600
}