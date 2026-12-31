import Foundation

/// 上游 AudioModeCoverLayoutPolicy.kt 的 Swift 对照：音频模式封面样式/居中尺寸/页面翻转变换。
let AUDIO_MODE_COVER_WIDTH_FRACTION: Float = 0.92
let AUDIO_MODE_COVER_MIN_VERTICAL_CLEARANCE_DP = 8
let AUDIO_MODE_COVER_CORNER_RADIUS_DP = 26
let AUDIO_MODE_COVER_SHADOW_ELEVATION_DP = 28
let AUDIO_MODE_BACKGROUND_SCRIM_ALPHA_PERCENT = 46
let AUDIO_MODE_COVER_ASPECT_WIDTH = 16
let AUDIO_MODE_COVER_ASPECT_HEIGHT = 10
let AUDIO_MODE_COVER_FLOW_MAX_ROTATION_DEGREES = 18
let AUDIO_MODE_COVER_FLOW_MAX_TRANSLATION_DP = 34
let AUDIO_MODE_COVER_FLOW_MAX_SCALE_LOSS_PERCENT = 10
let AUDIO_MODE_COVER_FLOW_MAX_ALPHA_LOSS_PERCENT = 28

struct AudioModeCoverArtworkStyle: Equatable {
    let cornerRadiusDp: Int
    let shadowElevationDp: Int
    let backgroundScrimAlphaPercent: Int
    let aspectWidth: Int
    let aspectHeight: Int
    let maxRotationDegrees: Int
    let maxTranslationDp: Int
    let maxScaleLossPercent: Int
    let maxAlphaLossPercent: Int
}

struct AudioModeArtworkSizeDp: Equatable {
    let widthDp: Int
    let heightDp: Int
}

struct AudioModeVerticalPageTransform: Equatable {
    let rotationXDegrees: Float
    let translationYDp: Float
    let scale: Float
    let alpha: Float
    let pivotFractionY: Float
}

enum AudioModeCoverLayoutPolicy {
    static func resolveAudioModeCoverArtworkStyle() -> AudioModeCoverArtworkStyle {
        AudioModeCoverArtworkStyle(cornerRadiusDp: AUDIO_MODE_COVER_CORNER_RADIUS_DP, shadowElevationDp: AUDIO_MODE_COVER_SHADOW_ELEVATION_DP, backgroundScrimAlphaPercent: AUDIO_MODE_BACKGROUND_SCRIM_ALPHA_PERCENT, aspectWidth: AUDIO_MODE_COVER_ASPECT_WIDTH, aspectHeight: AUDIO_MODE_COVER_ASPECT_HEIGHT, maxRotationDegrees: AUDIO_MODE_COVER_FLOW_MAX_ROTATION_DEGREES, maxTranslationDp: AUDIO_MODE_COVER_FLOW_MAX_TRANSLATION_DP, maxScaleLossPercent: AUDIO_MODE_COVER_FLOW_MAX_SCALE_LOSS_PERCENT, maxAlphaLossPercent: AUDIO_MODE_COVER_FLOW_MAX_ALPHA_LOSS_PERCENT)
    }

    static func resolveAudioModeCenteredCoverSizeDp(availableWidthDp: Int, availableHeightDp: Int, widthFraction: Float = AUDIO_MODE_COVER_WIDTH_FRACTION, minVerticalClearanceDp: Int = AUDIO_MODE_COVER_MIN_VERTICAL_CLEARANCE_DP) -> Int {
        let widthBound = Int((Float(availableWidthDp) * widthFraction).rounded())
        let heightBound = max(availableHeightDp - minVerticalClearanceDp * 2, 0)
        return min(widthBound, heightBound)
    }

    static func resolveAudioModeArtworkSizeDp(availableWidthDp: Int, availableHeightDp: Int, widthFraction: Float = AUDIO_MODE_COVER_WIDTH_FRACTION, minVerticalClearanceDp: Int = AUDIO_MODE_COVER_MIN_VERTICAL_CLEARANCE_DP, aspectWidth: Int = AUDIO_MODE_COVER_ASPECT_WIDTH, aspectHeight: Int = AUDIO_MODE_COVER_ASPECT_HEIGHT) -> AudioModeArtworkSizeDp {
        if availableWidthDp <= 0 || availableHeightDp <= 0 || aspectWidth <= 0 || aspectHeight <= 0 { return AudioModeArtworkSizeDp(widthDp: 0, heightDp: 0) }
        let widthBound = Int((Float(availableWidthDp) * widthFraction).rounded())
        let heightBound = max(availableHeightDp - minVerticalClearanceDp * 2, 0)
        let widthFromHeight = Int((Float(heightBound) * Float(aspectWidth) / Float(aspectHeight)).rounded())
        let width = max(min(widthBound, widthFromHeight), 0)
        let height = Int((Float(width) * Float(aspectHeight) / Float(aspectWidth)).rounded())
        return AudioModeArtworkSizeDp(widthDp: width, heightDp: height)
    }

    static func resolveAudioModeVerticalPageTransform(pageOffset: Float, style: AudioModeCoverArtworkStyle) -> AudioModeVerticalPageTransform {
        let clampedOffset = min(max(pageOffset, -1), 1)
        let distance = abs(clampedOffset)
        let maxAlphaLoss = Float(style.maxAlphaLossPercent) / 100
        return AudioModeVerticalPageTransform(rotationXDegrees: clampedOffset * Float(style.maxRotationDegrees), translationYDp: clampedOffset * -Float(style.maxTranslationDp), scale: 1, alpha: 1 - min(max(distance * maxAlphaLoss, 0), maxAlphaLoss), pivotFractionY: clampedOffset < 0 ? 1 : 0)
    }
}