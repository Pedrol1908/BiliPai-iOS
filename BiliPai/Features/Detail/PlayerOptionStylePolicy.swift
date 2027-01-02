import Foundation

/// 上游 video/ui/components/PlayerOptionStyle.kt 的 Swift 对照：播放器选项自绘仅 Miuix 非玻璃路径收口；MD3 与玻璃沿用调用方原样式，画面深色面板显式传深色底面。
enum PlayerOptionStylePath: String, Equatable {
    case miuixNonGlass = "MIUIX_NON_GLASS", material3OrGlass = "MATERIAL3_OR_GLASS"
}

struct PlayerOptionStyleSpec: Equatable {
    var selected: Bool
    var usesCustomSelection: Bool
    var explicitDarkSurface: Bool
}

func resolvePlayerOptionStyleSpec(selected: Bool, isMiuixNonGlass: Bool, usesExplicitDarkSurface: Bool = true) -> PlayerOptionStyleSpec {
    PlayerOptionStyleSpec(selected: selected, usesCustomSelection: selected && isMiuixNonGlass, explicitDarkSurface: usesExplicitDarkSurface)
}

/// 非自绘路径直接使用 fallback 颜色与 fallback 形状。
func shouldUseFallbackPlayerOptionStyle(selected: Bool, isMiuixNonGlass: Bool) -> Bool {
    !(selected && isMiuixNonGlass)
}

func resolvePlayerOptionSelectionShape(isMiuixNonGlass: Bool, fallbackShape: String, selectionIndicatorShape: String) -> String {
    isMiuixNonGlass ? selectionIndicatorShape : fallbackShape
}