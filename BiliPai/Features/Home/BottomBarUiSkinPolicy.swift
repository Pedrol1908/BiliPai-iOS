import Foundation

/// 上游 home/components/BottomBarUiSkin.kt 的 Swift 对照：底栏 UI 皮肤（插画底栏需背景+图标且非平板、图标尺寸 slot-8 钳制 24..52dp、Dock 高度/图标/间距 Token）。
func shouldUseIllustratedSkinBottomBar(hasBackground: Bool, hasIcons: Bool, isTablet: Bool) -> Bool {
    hasBackground && hasIcons && !isTablet
}

func resolveIllustratedSkinIconSize(slotWidthDp: Float) -> Float {
    min(max(slotWidthDp - 8, 24), 52)
}

struct BottomBarSkinDockMetricsSpec: Equatable {
    var iconSizeToken: String
    var dockHeightToken: String
    var contentPaddingHorizontalToken: String
    var iconLabelGapToken: String
    var dockIconTopPaddingToken: String
    var dockLabelBottomPaddingToken: String
    var miuixDockIconSizeToken: String
    var compactHomeIconSizeToken: String
}

func resolveBottomBarSkinDockMetricsSpec() -> BottomBarSkinDockMetricsSpec {
    BottomBarSkinDockMetricsSpec(iconSizeToken: "DoubleExtraLarge", dockHeightToken: "TripleExtraLarge+Large", contentPaddingHorizontalToken: "ExtraSmall", iconLabelGapToken: "Micro", dockIconTopPaddingToken: "ExtraSmall", dockLabelBottomPaddingToken: "ExtraSmall", miuixDockIconSizeToken: "DoubleExtraLarge", compactHomeIconSizeToken: "DoubleExtraLarge")
}

func resolveMiuixDockedBottomBarItemHeight(hasUiSkinDecoration: Bool) -> String {
    hasUiSkinDecoration ? "TripleExtraLarge+Large" : "TripleExtraLarge+Large"
}