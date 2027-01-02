import Foundation

/// 上游 settings/ThemeHomePreview.kt 的 Swift 对照：主题首页预览小卡（选中态、主题色采样、16:9 比例、圆角与无障碍描述、可组合单选组语义）。
struct ThemeHomePreviewSpec: Equatable {
    var selected: Bool
    var aspectRatio: Float = 16.0 / 9.0
    var cornerRadiusDp: Float = 10
    var primaryColorHex: String
    var secondaryColorHex: String
    var contentDescription: String
    var selectableGrouped: Bool = true
}

func resolveThemeHomePreviewSpec(themeId: String, themeName: String, selectedThemeId: String?, primaryArgb: UInt32, secondaryArgb: UInt32) -> ThemeHomePreviewSpec {
    let selected = themeId == selectedThemeId
    let desc = selected ? "当前主题：\(themeName)" : "主题：\(themeName)"
    return ThemeHomePreviewSpec(selected: selected, primaryColorHex: String(format: "#%08X", primaryArgb), secondaryColorHex: String(format: "#%08X", secondaryArgb), contentDescription: desc)
}

func shouldAnimateThemeHomePreviewSelection() -> Bool { true }