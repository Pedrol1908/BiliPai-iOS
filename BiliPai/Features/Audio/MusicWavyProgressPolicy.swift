import Foundation

/// 上游 MusicWavyProgressPolicy.kt 的 Swift 对照：音乐波浪进度条显示与进度换算。
enum MusicWavyProgressPolicy {
    static let amplitudeDp = 6
    static let wavelengthDp = 22
    static let strokeDp = 3
    static let thumbDp = 12

    static func shouldAnimateMusicWavyProgress(isPlaying: Bool, isDragging: Bool, reduceMotion: Bool) -> Bool {
        isPlaying && !isDragging && !reduceMotion
    }

    static func shouldUseNativeThemeMusicProgress(glassEnabled: Bool, uiStyle: MusicUiStyle) -> Bool {
        !glassEnabled || uiStyle == .miuix
    }

    static func shouldUseMusicWavyProgress(glassEnabled: Bool, uiStyle: MusicUiStyle, isPlaying: Bool, isDragging: Bool, reduceMotion: Bool) -> Bool {
        !shouldUseNativeThemeMusicProgress(glassEnabled: glassEnabled, uiStyle: uiStyle) && shouldAnimateMusicWavyProgress(isPlaying: isPlaying, isDragging: isDragging, reduceMotion: reduceMotion)
    }

    static func resolveMusicProgressFraction(value: Float, rangeStart: Float, rangeEnd: Float) -> Float {
        let span = rangeEnd - rangeStart
        if span <= 0 { return 0 }
        return min(max((value - rangeStart) / span, 0), 1)
    }

    static func resolveMusicProgressValue(fraction: Float, rangeStart: Float, rangeEnd: Float) -> Float {
        let clamped = min(max(fraction, 0), 1)
        return rangeStart + (rangeEnd - rangeStart) * clamped
    }
}