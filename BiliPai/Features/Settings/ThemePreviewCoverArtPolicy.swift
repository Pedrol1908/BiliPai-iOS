import Foundation

/// 上游 settings/ThemePreviewCoverArt.kt 的 Swift 对照：主题配色预览封面插画参数（城市与声波两种变体、渐变色与柱高序列）。
let THEME_PREVIEW_GRADIENT_HIGHLIGHT_ALPHA: Float = 0.28
let THEME_PREVIEW_GRADIENT_RIDGE_ALPHA: Float = 0.14
let THEME_PREVIEW_CITY_BAR_HEIGHTS: [Float] = [0.38, 0.65, 0.48, 0.8, 0.52, 0.34]
let THEME_PREVIEW_SONIC_BAR_HEIGHTS: [Float] = [0.18, 0.36, 0.56, 0.8, 0.48, 0.66, 0.32, 0.16]

enum ThemePreviewCoverVariant: Int, Equatable {
    case city = 0, sonic = 1
}

struct ThemePreviewCoverArtSpec: Equatable {
    var variant: ThemePreviewCoverVariant
    var barHeights: [Float]
    var highlightAlpha: Float
    var ridgeAlpha: Float
    var usesNetworkImage: Bool = false
    var dependsOnGlassSwitch: Bool = false
}

func resolveThemePreviewCoverArtSpec(variant: ThemePreviewCoverVariant) -> ThemePreviewCoverArtSpec {
    ThemePreviewCoverArtSpec(variant: variant, barHeights: variant == .city ? THEME_PREVIEW_CITY_BAR_HEIGHTS : THEME_PREVIEW_SONIC_BAR_HEIGHTS, highlightAlpha: THEME_PREVIEW_GRADIENT_HIGHLIGHT_ALPHA, ridgeAlpha: THEME_PREVIEW_GRADIENT_RIDGE_ALPHA)
}

func resolveThemePreviewCoverArtSpec(coverVariant: Int) -> ThemePreviewCoverArtSpec {
    resolveThemePreviewCoverArtSpec(variant: coverVariant == 0 ? .city : .sonic)
}

/// 声波变体每 3 根柱子使用一次 ridge 色（index % 3 == 0）。
func themePreviewBarUsesRidgeColor(variant: ThemePreviewCoverVariant, index: Int) -> Bool {
    if variant == .city { return false }
    return index % 3 == 0
}