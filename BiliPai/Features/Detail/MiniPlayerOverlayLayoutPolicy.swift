import Foundation

/// 上游 MiniPlayerOverlayLayoutPolicy.kt 的 Swift 对照：迷你播放器按窗口宽度的尺寸规格与自适应宽高比尺寸。
struct MiniPlayerOverlayLayoutPolicy: Equatable {
    let miniPlayerWidthDp: Int
    let miniPlayerHeightDp: Int
    let outerPaddingDp: Int
    let headerHeightDp: Int
    let cardCornerRadiusDp: Int
    let cardShadowDp: Int
    let cardElevationDp: Int
    let dragTopInsetDp: Int
    let dragBottomInsetDp: Int
    let titleFontSp: Int
    let titleStartPaddingDp: Int
    let titleEndPaddingDp: Int
    let headerButtonSizeDp: Int
    let headerButtonIconSizeDp: Int
    let headerButtonIconPaddingDp: Int
    let headerButtonRowEndPaddingDp: Int
    let headerButtonSpacingDp: Int
    let controlsGradientHeightDp: Int
    let centerPlayIconPaddingDp: Int
    let centerPlayIconSizeDp: Int
    let seekHintBottomPaddingDp: Int
    let seekHintCornerRadiusDp: Int
    let seekHintFontSp: Int
    let seekHintHorizontalPaddingDp: Int
    let seekHintVerticalPaddingDp: Int
    let dragHintBottomPaddingDp: Int
    let dragHintFontSp: Int
    let progressBarHeightDp: Int
    let stashedWidthDp: Int
    let stashedHeightDp: Int
    let stashedSideCornerExtraDp: Int
    let stashedIconSizeDp: Int
    let stashedShadowDp: Int
}

struct AdaptiveMiniPlayerDimensions: Equatable {
    var widthDp: Float
    var heightDp: Float
    let aspectRatio: Float
}

enum MiniPlayerOverlayLayoutPolicyResolver {
    static func resolveMiniPlayerOverlayLayoutPolicy(widthDp: Int) -> MiniPlayerOverlayLayoutPolicy {
        if widthDp >= 1600 {
            return MiniPlayerOverlayLayoutPolicy(miniPlayerWidthDp: 320, miniPlayerHeightDp: 180, outerPaddingDp: 16, headerHeightDp: 32, cardCornerRadiusDp: 18, cardShadowDp: 18, cardElevationDp: 14, dragTopInsetDp: 60, dragBottomInsetDp: 120, titleFontSp: 12, titleStartPaddingDp: 10, titleEndPaddingDp: 128, headerButtonSizeDp: 28, headerButtonIconSizeDp: 16, headerButtonIconPaddingDp: 6, headerButtonRowEndPaddingDp: 6, headerButtonSpacingDp: 4, controlsGradientHeightDp: 44, centerPlayIconPaddingDp: 12, centerPlayIconSizeDp: 30, seekHintBottomPaddingDp: 18, seekHintCornerRadiusDp: 12, seekHintFontSp: 13, seekHintHorizontalPaddingDp: 14, seekHintVerticalPaddingDp: 7, dragHintBottomPaddingDp: 8, dragHintFontSp: 10, progressBarHeightDp: 2, stashedWidthDp: 44, stashedHeightDp: 52, stashedSideCornerExtraDp: 12, stashedIconSizeDp: 22, stashedShadowDp: 10)
        }
        if widthDp >= 840 {
            return MiniPlayerOverlayLayoutPolicy(miniPlayerWidthDp: 300, miniPlayerHeightDp: 168, outerPaddingDp: 14, headerHeightDp: 30, cardCornerRadiusDp: 17, cardShadowDp: 17, cardElevationDp: 13, dragTopInsetDp: 56, dragBottomInsetDp: 110, titleFontSp: 12, titleStartPaddingDp: 9, titleEndPaddingDp: 120, headerButtonSizeDp: 26, headerButtonIconSizeDp: 15, headerButtonIconPaddingDp: 5, headerButtonRowEndPaddingDp: 5, headerButtonSpacingDp: 3, controlsGradientHeightDp: 42, centerPlayIconPaddingDp: 11, centerPlayIconSizeDp: 29, seekHintBottomPaddingDp: 17, seekHintCornerRadiusDp: 10, seekHintFontSp: 12, seekHintHorizontalPaddingDp: 13, seekHintVerticalPaddingDp: 6, dragHintBottomPaddingDp: 7, dragHintFontSp: 10, progressBarHeightDp: 2, stashedWidthDp: 42, stashedHeightDp: 50, stashedSideCornerExtraDp: 10, stashedIconSizeDp: 21, stashedShadowDp: 9)
        }
        if widthDp >= 600 {
            return MiniPlayerOverlayLayoutPolicy(miniPlayerWidthDp: 280, miniPlayerHeightDp: 157, outerPaddingDp: 12, headerHeightDp: 28, cardCornerRadiusDp: 16, cardShadowDp: 16, cardElevationDp: 12, dragTopInsetDp: 50, dragBottomInsetDp: 100, titleFontSp: 11, titleStartPaddingDp: 8, titleEndPaddingDp: 112, headerButtonSizeDp: 24, headerButtonIconSizeDp: 14, headerButtonIconPaddingDp: 5, headerButtonRowEndPaddingDp: 4, headerButtonSpacingDp: 2, controlsGradientHeightDp: 40, centerPlayIconPaddingDp: 10, centerPlayIconSizeDp: 28, seekHintBottomPaddingDp: 16, seekHintCornerRadiusDp: 8, seekHintFontSp: 12, seekHintHorizontalPaddingDp: 12, seekHintVerticalPaddingDp: 6, dragHintBottomPaddingDp: 6, dragHintFontSp: 9, progressBarHeightDp: 2, stashedWidthDp: 40, stashedHeightDp: 48, stashedSideCornerExtraDp: 8, stashedIconSizeDp: 20, stashedShadowDp: 8)
        }
        return MiniPlayerOverlayLayoutPolicy(miniPlayerWidthDp: 220, miniPlayerHeightDp: 130, outerPaddingDp: 12, headerHeightDp: 28, cardCornerRadiusDp: 16, cardShadowDp: 16, cardElevationDp: 12, dragTopInsetDp: 50, dragBottomInsetDp: 100, titleFontSp: 11, titleStartPaddingDp: 8, titleEndPaddingDp: 112, headerButtonSizeDp: 24, headerButtonIconSizeDp: 14, headerButtonIconPaddingDp: 5, headerButtonRowEndPaddingDp: 4, headerButtonSpacingDp: 2, controlsGradientHeightDp: 40, centerPlayIconPaddingDp: 10, centerPlayIconSizeDp: 28, seekHintBottomPaddingDp: 16, seekHintCornerRadiusDp: 8, seekHintFontSp: 12, seekHintHorizontalPaddingDp: 12, seekHintVerticalPaddingDp: 6, dragHintBottomPaddingDp: 6, dragHintFontSp: 9, progressBarHeightDp: 2, stashedWidthDp: 40, stashedHeightDp: 48, stashedSideCornerExtraDp: 8, stashedIconSizeDp: 20, stashedShadowDp: 8)
    }

    static func resolveAdaptiveMiniPlayerDimensions(videoAspectRatio: Float, currentWidthDp: Float, defaultHeightDp: Float, maxWidthDp: Float = .infinity, maxHeightDp: Float = .infinity) -> AdaptiveMiniPlayerDimensions {
        let safeAspect: Float
        if videoAspectRatio.isFinite && videoAspectRatio > 0 { safeAspect = min(max(videoAspectRatio, 0.45), 2.39) }
        else { safeAspect = 16.0 / 9.0 }
        let dimensions: AdaptiveMiniPlayerDimensions
        if safeAspect >= 1 {
            let width = max(currentWidthDp, 120)
            dimensions = AdaptiveMiniPlayerDimensions(widthDp: width, heightDp: width / safeAspect, aspectRatio: safeAspect)
        } else {
            let scale = max(currentWidthDp / 220, 0.5)
            let baseHeight = min(max(defaultHeightDp * 1.55, 180), 320)
            let height = min(max(baseHeight * scale, 160), 450)
            dimensions = AdaptiveMiniPlayerDimensions(widthDp: height * safeAspect, heightDp: height, aspectRatio: safeAspect)
        }
        let fitScale = min(1, max(maxWidthDp, 1) / dimensions.widthDp, max(maxHeightDp, 1) / dimensions.heightDp)
        return AdaptiveMiniPlayerDimensions(widthDp: dimensions.widthDp * fitScale, heightDp: dimensions.heightDp * fitScale, aspectRatio: dimensions.aspectRatio)
    }
}

extension MiniPlayerOverlayLayoutPolicy {
    func dimensionsForWindow(videoAspectRatio: Float, widthDp: Float, screenWidthDp: Int, screenHeightDp: Int) -> AdaptiveMiniPlayerDimensions {
        MiniPlayerOverlayLayoutPolicyResolver.resolveAdaptiveMiniPlayerDimensions(videoAspectRatio: videoAspectRatio, currentWidthDp: widthDp, defaultHeightDp: Float(miniPlayerHeightDp), maxWidthDp: Float(max(screenWidthDp - outerPaddingDp * 2, 1)), maxHeightDp: Float(max(screenHeightDp - outerPaddingDp * 2 - dragTopInsetDp - dragBottomInsetDp, 1)))
    }
}