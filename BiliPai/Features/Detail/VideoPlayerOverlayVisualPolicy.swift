import Foundation

/// 上游 VideoPlayerOverlayVisualPolicy.kt 的 Swift 对照：播放器覆盖层按窗口宽度的尺寸规格、竖屏精简/全屏模式与底部全屏按钮判定。
struct VideoPlayerOverlayVisualPolicy: Equatable {
    let topScrimHeightDp: Int
    let bottomScrimHeightDp: Int
    let lockButtonEndPaddingDp: Int
    let lockButtonSizeDp: Int
    let lockButtonCornerRadiusDp: Int
    let lockIconSizeDp: Int
    let statsTopPaddingDp: Int
    let statsEndPaddingDp: Int
    let statsHorizontalPaddingDp: Int
    let statsVerticalPaddingDp: Int
    let statsCornerRadiusDp: Int
    let statsFontSp: Int
    let qualitySwitchCornerRadiusDp: Int
    let qualitySwitchOuterPaddingDp: Int
    let qualitySwitchContentHorizontalPaddingDp: Int
    let qualitySwitchContentVerticalPaddingDp: Int
    let qualitySwitchContentSpacingDp: Int
    let qualitySwitchMessageFontSp: Int
    let interactionIconSizeDp: Int
    let interactionLabelFontSp: Int
    let interactionLabelTopSpacingDp: Int
    let tripleActionSpacingDp: Int
    let tripleRingExtraSizeDp: Int
}

let PORTRAIT_FULLSCREEN_CHROME_MIN_HEIGHT_DP = 600

struct VideoPlayerOverlayChromeMode: Equatable {
    let simplifiedPortraitChrome: Bool
    let portraitFullscreenChrome: Bool
}

enum VideoPlayerOverlayVisualPolicyResolver {
    static func resolveVideoPlayerOverlayVisualPolicy(widthDp: Int, compact: Bool = false) -> VideoPlayerOverlayVisualPolicy {
        if widthDp >= 1600 {
            return VideoPlayerOverlayVisualPolicy(topScrimHeightDp: compact ? 150 : 200, bottomScrimHeightDp: compact ? 210 : 280, lockButtonEndPaddingDp: 40, lockButtonSizeDp: 64, lockButtonCornerRadiusDp: 16, lockIconSizeDp: 30, statsTopPaddingDp: 104, statsEndPaddingDp: 36, statsHorizontalPaddingDp: 12, statsVerticalPaddingDp: 6, statsCornerRadiusDp: 6, statsFontSp: 14, qualitySwitchCornerRadiusDp: 16, qualitySwitchOuterPaddingDp: 32, qualitySwitchContentHorizontalPaddingDp: 32, qualitySwitchContentVerticalPaddingDp: 20, qualitySwitchContentSpacingDp: 16, qualitySwitchMessageFontSp: 16, interactionIconSizeDp: 28, interactionLabelFontSp: 12, interactionLabelTopSpacingDp: 6, tripleActionSpacingDp: 20, tripleRingExtraSizeDp: 16)
        }
        if widthDp >= 840 {
            return VideoPlayerOverlayVisualPolicy(topScrimHeightDp: compact ? 126 : 168, bottomScrimHeightDp: compact ? 180 : 240, lockButtonEndPaddingDp: 30, lockButtonSizeDp: 56, lockButtonCornerRadiusDp: 14, lockIconSizeDp: 26, statsTopPaddingDp: 92, statsEndPaddingDp: 28, statsHorizontalPaddingDp: 10, statsVerticalPaddingDp: 5, statsCornerRadiusDp: 5, statsFontSp: 13, qualitySwitchCornerRadiusDp: 14, qualitySwitchOuterPaddingDp: 28, qualitySwitchContentHorizontalPaddingDp: 28, qualitySwitchContentVerticalPaddingDp: 18, qualitySwitchContentSpacingDp: 14, qualitySwitchMessageFontSp: 15, interactionIconSizeDp: 26, interactionLabelFontSp: 11, interactionLabelTopSpacingDp: 5, tripleActionSpacingDp: 18, tripleRingExtraSizeDp: 14)
        }
        if widthDp >= 600 {
            return VideoPlayerOverlayVisualPolicy(topScrimHeightDp: compact ? 114 : 152, bottomScrimHeightDp: compact ? 165 : 220, lockButtonEndPaddingDp: 26, lockButtonSizeDp: 52, lockButtonCornerRadiusDp: 13, lockIconSizeDp: 25, statsTopPaddingDp: 86, statsEndPaddingDp: 26, statsHorizontalPaddingDp: 9, statsVerticalPaddingDp: 4, statsCornerRadiusDp: 4, statsFontSp: 12, qualitySwitchCornerRadiusDp: 13, qualitySwitchOuterPaddingDp: 26, qualitySwitchContentHorizontalPaddingDp: 26, qualitySwitchContentVerticalPaddingDp: 17, qualitySwitchContentSpacingDp: 13, qualitySwitchMessageFontSp: 14, interactionIconSizeDp: 25, interactionLabelFontSp: 10, interactionLabelTopSpacingDp: 4, tripleActionSpacingDp: 17, tripleRingExtraSizeDp: 13)
        }
        return VideoPlayerOverlayVisualPolicy(topScrimHeightDp: compact ? 105 : 140, bottomScrimHeightDp: compact ? 150 : 200, lockButtonEndPaddingDp: 24, lockButtonSizeDp: 48, lockButtonCornerRadiusDp: 12, lockIconSizeDp: 24, statsTopPaddingDp: 80, statsEndPaddingDp: 24, statsHorizontalPaddingDp: 8, statsVerticalPaddingDp: 4, statsCornerRadiusDp: 4, statsFontSp: 12, qualitySwitchCornerRadiusDp: 12, qualitySwitchOuterPaddingDp: 24, qualitySwitchContentHorizontalPaddingDp: 24, qualitySwitchContentVerticalPaddingDp: 16, qualitySwitchContentSpacingDp: 12, qualitySwitchMessageFontSp: 14, interactionIconSizeDp: 24, interactionLabelFontSp: 10, interactionLabelTopSpacingDp: 4, tripleActionSpacingDp: 16, tripleRingExtraSizeDp: 12)
    }

    static func resolveVideoPlayerOverlayChromeMode(isFullscreen: Bool, viewportIsLandscape: Bool, configurationIsPortrait: Bool, isInMultiWindowOrFloatingMode: Bool, viewportHeightDp: Int, singleVideoFullscreen: Bool = false) -> VideoPlayerOverlayChromeMode {
        let simplified: Bool
        if isFullscreen { simplified = !viewportIsLandscape && !singleVideoFullscreen }
        else { simplified = configurationIsPortrait }
        let portraitFullscreen = isFullscreen && simplified && !isInMultiWindowOrFloatingMode && viewportHeightDp >= PORTRAIT_FULLSCREEN_CHROME_MIN_HEIGHT_DP
        return VideoPlayerOverlayChromeMode(simplifiedPortraitChrome: simplified, portraitFullscreenChrome: portraitFullscreen)
    }

    static func shouldShowBottomFullscreenToggle(isFullscreen: Bool, viewportIsLandscape: Bool, portraitFullscreenChrome: Bool) -> Bool {
        !isFullscreen || viewportIsLandscape || !portraitFullscreenChrome
    }
}