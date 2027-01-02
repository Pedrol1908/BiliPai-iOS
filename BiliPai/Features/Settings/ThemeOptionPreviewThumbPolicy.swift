import Foundation

/// 上游 settings/ThemeOptionPreviewThumb.kt 的 Swift 对照：外观单选示意图（浅色/普通深色/深色方案类型、固定尺寸圆角缩略图与调色板参数）。
enum ThemeOptionPreviewKind: String, CaseIterable, Equatable {
    case light = "LIGHT", dark = "DARK", amoled = "AMOLED"

    var label: String {
        switch self {
        case .light: return "浅色"
        case .dark: return "深色"
        case .amoled: return "纯黑"
        }
    }
    var isDark: Bool { self != .light }
}

struct ThemeOptionPreviewThumbSpec: Equatable {
    var kind: ThemeOptionPreviewKind
    var widthDp: Float = 56
    var heightDp: Float = 36
    var cornerRadiusDp: Float = 8
    var paletteStyle: String
    var usesContrast: Bool = true
}

func resolveThemeOptionPreviewThumbSpec(kind: ThemeOptionPreviewKind, paletteStyle: String) -> ThemeOptionPreviewThumbSpec {
    ThemeOptionPreviewThumbSpec(kind: kind, paletteStyle: paletteStyle)
}

func resolveThemeOptionPreviewColorSchemeKind(_ spec: ThemeOptionPreviewThumbSpec) -> String {
    spec.kind == .amoled ? "DARK_BLACK" : (spec.kind.isDark ? "DARK" : "LIGHT")
}