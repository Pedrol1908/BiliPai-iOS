import Foundation

/// 上游 settings/ThemePresentationQuickBar.kt 的 Swift 对照：界面风格（Material 3 / Miuix）选项、当前激活映射与切换目标。
enum AppThemePresentationOption: String, CaseIterable, Equatable {
    case material3 = "MATERIAL3", miuix = "MIUIX"

    var title: String { self == .material3 ? "Material 3" : "Miuix" }
    var subtitle: String { self == .material3 ? "谷歌原生" : "澎湃原生" }
}

func resolveActiveThemePresentation(uiStyleRaw: String) -> AppThemePresentationOption {
    uiStyleRaw.lowercased() == "miuix" ? .miuix : .material3
}

/// 切换界面风格时保留当前液态玻璃开关（由调用方在揭示转场后写回）。
func resolveThemePresentationTarget(option: AppThemePresentationOption, currentLiquidGlassEnabled: Bool) -> (style: String, liquidGlassEnabled: Bool) {
    (option == .miuix ? "miuix" : "material3", currentLiquidGlassEnabled)
}

func resolveThemePresentationSubtitle(option: AppThemePresentationOption) -> String { option.subtitle }