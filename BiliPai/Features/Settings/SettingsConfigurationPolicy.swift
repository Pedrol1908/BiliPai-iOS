import Foundation

/// 上游 settings/SettingsConfiguration.kt 的 Swift 对照：设置配置常量与图标字形选项（Phosphor/Phosphor Global/Original 的标题与描述映射）。
let SETTINGS_ICON_GLYPHS_SETTING_ID = "appearance.settings_icon_glyphs"

enum SettingsIconGlyphOption: String, CaseIterable, Equatable {
    case phosphor = "PHOSPHOR"
    case phosphorGlobal = "PHOSPHOR_GLOBAL"
    case original = "ORIGINAL"

    var label: String {
        switch self {
        case .phosphor: return "Phosphor"
        case .phosphorGlobal: return "Phosphor（全局）"
        case .original: return "原始图标"
        }
    }

    var description: String {
        switch self {
        case .phosphor: return "使用 Phosphor 线性图标"
        case .phosphorGlobal: return "全局统一替换为 Phosphor 图标"
        case .original: return "保留应用原始图标样式"
        }
    }
}

func resolveSettingsIconGlyphOption(_ raw: String?) -> SettingsIconGlyphOption {
    SettingsIconGlyphOption(rawValue: raw ?? "") ?? .phosphor
}