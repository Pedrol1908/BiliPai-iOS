import Foundation

/// 上游 video/ui/components/DanmakuSettingsPanelAppearance.kt 的 Swift 对照：弹幕设置面板表面/文字/强调色 token 解析。
struct DanmakuSettingsPanelSurfaceColors: Equatable {
    var surface: AppRGBA
    var surfaceVariant: AppRGBA
    var surfaceContainerHigh: AppRGBA
    var onSurface: AppRGBA
    var onSurfaceVariant: AppRGBA
    var primary: AppRGBA
    var outlineVariant: AppRGBA
}

struct DanmakuPanelColorScheme: Equatable {
    var surface: AppRGBA
    var surfaceVariant: AppRGBA
    var surfaceContainerHigh: AppRGBA
    var onSurface: AppRGBA
    var onSurfaceVariant: AppRGBA
    var primary: AppRGBA
    var outlineVariant: AppRGBA
}

func resolveDanmakuSettingsPanelSurfaceColors(_ scheme: DanmakuPanelColorScheme) -> DanmakuSettingsPanelSurfaceColors {
    DanmakuSettingsPanelSurfaceColors(surface: scheme.surface, surfaceVariant: scheme.surfaceVariant, surfaceContainerHigh: scheme.surfaceContainerHigh, onSurface: scheme.onSurface, onSurfaceVariant: scheme.onSurfaceVariant, primary: scheme.primary, outlineVariant: scheme.outlineVariant)
}

/// 面板分隔线使用 outlineVariant，分组分隔线使用 surfaceContainerHigh。
func resolveDanmakuPanelDividerColor(_ colors: DanmakuSettingsPanelSurfaceColors, isSectionDivider: Bool) -> AppRGBA {
    isSectionDivider ? colors.surfaceContainerHigh : colors.outlineVariant
}