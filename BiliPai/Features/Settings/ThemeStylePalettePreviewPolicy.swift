import Foundation

/// 上游 settings/ThemeStylePalettePreview.kt 的 Swift 对照：色彩风格三色小样版式（22dp 圆形、主色/第三色/主色容器三区与描边）。
struct ThemeStyleSwatchSpec: Equatable {
    var sizeDp: Float = 22
    var circularClip: Bool = true
    var hasOutlineBorder: Bool = true
    var outlineWidthDp: Float = 1
    var topAreaColor: String = "primary"
    var bottomLeftColor: String = "tertiary"
    var bottomRightColor: String = "primaryContainer"
    var dependsOnLiquidGlass: Bool = false
}

func resolveThemeStyleSwatchSpec(sizeDp: Float = 22) -> ThemeStyleSwatchSpec {
    ThemeStyleSwatchSpec(sizeDp: max(sizeDp, 0))
}

func shouldAddThemeStyleSwatchOutline(hasSurfaceDivider: Bool) -> Bool { hasSurfaceDivider }