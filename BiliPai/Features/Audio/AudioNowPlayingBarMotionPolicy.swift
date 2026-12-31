import Foundation

/// 上游 AudioNowPlayingBarMotionPolicy.kt 的 Swift 对照：听视频 NowPlaying 条尺寸/透明度/行布局计算。
struct AudioNowPlayingBarRowMetrics: Equatable {
    let coverPx: Int
    let horizontalPaddingPx: Int
    let spacerPx: Int
    let playWidthPx: Int
    let extraWidthPx: Int
    let titleWidthPx: Int
    let contentStartPx: Int
    let artistHeightPx: Int
    let controlHeightPx: Int
}

enum AudioNowPlayingBarMotionPolicy {
    private static func clamp01(_ value: Float) -> Float { min(max(value, 0), 1) }

    static func resolveAudioNowPlayingCoverSizeDp(mergeProgress: Float, searchProgress: Float) -> Float {
        32 - 4 * clamp01(mergeProgress) * (1 - clamp01(searchProgress))
    }

    static func resolveAudioNowPlayingBarHeightDp(mergeProgress: Float, searchProgress: Float) -> Float {
        resolveAudioNowPlayingCoverSizeDp(mergeProgress: mergeProgress, searchProgress: searchProgress) + 14
    }

    static func resolveAudioNowPlayingPrimaryProgress(searchProgress: Float) -> Float {
        1 - clamp01(searchProgress)
    }

    static func resolveAudioNowPlayingSupplementalProgress(mergeProgress: Float, searchProgress: Float) -> Float {
        (1 - clamp01(mergeProgress)) * resolveAudioNowPlayingPrimaryProgress(searchProgress: searchProgress)
    }

    static func resolveAudioNowPlayingPrimaryAlpha(searchProgress: Float) -> Float {
        let primary = resolveAudioNowPlayingPrimaryProgress(searchProgress: searchProgress)
        return clamp01((primary - 0.12) / 0.88)
    }

    static func resolveAudioNowPlayingSupplementalAlpha(mergeProgress: Float, searchProgress: Float) -> Float {
        let supplemental = resolveAudioNowPlayingSupplementalProgress(mergeProgress: mergeProgress, searchProgress: searchProgress)
        return clamp01((supplemental - 0.15) / 0.85)
    }

    static func resolveAudioNowPlayingBarRowMetrics(maxWidthPx: Int, mergeProgress: Float, searchProgress: Float, density: Float) -> AudioNowPlayingBarRowMetrics {
        let merge = clamp01(mergeProgress)
        let search = clamp01(searchProgress)
        let primary = resolveAudioNowPlayingPrimaryProgress(searchProgress: search)
        let supplemental = resolveAudioNowPlayingSupplementalProgress(mergeProgress: merge, searchProgress: search)
        func dp(_ value: Float) -> Int { max(0, Int((value * density).rounded())) }
        let cover = dp(resolveAudioNowPlayingCoverSizeDp(mergeProgress: merge, searchProgress: search))
        let horizontalPadding = dp((12 - 2 * merge) * primary)
        let spacer = dp((10 - 4 * merge) * primary)
        let controlHeightDp = resolveAudioNowPlayingBarHeightDp(mergeProgress: merge, searchProgress: search)
        let playWidth = dp(controlHeightDp * primary)
        let extraWidth = dp(controlHeightDp * supplemental)
        let artistHeight = dp(16 * supplemental)
        let controlHeight = dp(controlHeightDp)
        let innerWidth = max(0, maxWidthPx - horizontalPadding * 2)
        let remaining = max(0, innerWidth - cover - spacer - playWidth - extraWidth)
        let titleWidth = Int((Float(remaining) * primary).rounded())
        let packed = cover + spacer + titleWidth + playWidth + extraWidth
        let contentStart = horizontalPadding + Int((Float(max(0, innerWidth - packed)) * search / 2).rounded())
        return AudioNowPlayingBarRowMetrics(coverPx: cover, horizontalPaddingPx: horizontalPadding, spacerPx: spacer, playWidthPx: playWidth, extraWidthPx: extraWidth, titleWidthPx: titleWidth, contentStartPx: contentStart, artistHeightPx: artistHeight, controlHeightPx: controlHeight)
    }
}