import Foundation

/// 上游 LiveChromePalette.kt 的 Swift 对照：直播间浅/深色界面调色板（强调色/背景/表面/气泡/边框/文字）。
struct LiveChromePalette: Equatable {
    let isDark: Bool
    let accent: ProfileChromeColor
    let accentStrong: ProfileChromeColor
    let accentSoft: ProfileChromeColor
    let backgroundTop: ProfileChromeColor
    let backgroundBottom: ProfileChromeColor
    let surface: ProfileChromeColor
    let surfaceElevated: ProfileChromeColor
    let surfaceMuted: ProfileChromeColor
    let searchField: ProfileChromeColor
    let bubble: ProfileChromeColor
    let bubbleStrong: ProfileChromeColor
    let border: ProfileChromeColor
    let scrim: ProfileChromeColor
    let primaryText: ProfileChromeColor
    let secondaryText: ProfileChromeColor
    let tertiaryText: ProfileChromeColor
    let onAccent: ProfileChromeColor
}

func resolveLiveChromePalette(isDark: Bool, primary: ProfileChromeColor, onPrimary: ProfileChromeColor, background: ProfileChromeColor, surface: ProfileChromeColor, surfaceContainerLow: ProfileChromeColor, surfaceContainer: ProfileChromeColor, surfaceContainerHigh: ProfileChromeColor, surfaceContainerHighest: ProfileChromeColor, surfaceVariant: ProfileChromeColor, onBackground: ProfileChromeColor, onSurface: ProfileChromeColor, onSurfaceVariant: ProfileChromeColor, outline: ProfileChromeColor, outlineVariant: ProfileChromeColor) -> LiveChromePalette {
    LiveChromePalette(
        isDark: isDark,
        accent: primary,
        accentStrong: primary,
        accentSoft: primary.withAlpha(isDark ? 0.24 : 0.16),
        backgroundTop: background,
        backgroundBottom: isDark ? surface : surfaceContainerLow,
        surface: surface.withAlpha(isDark ? 0.92 : 0.98),
        surfaceElevated: isDark ? surfaceContainerHigh.withAlpha(0.96) : surface,
        surfaceMuted: isDark ? surfaceContainer.withAlpha(0.92) : surfaceContainerHighest,
        searchField: isDark ? surfaceContainerHigh : surfaceContainerHighest,
        bubble: isDark ? surfaceContainerHigh.withAlpha(0.82) : surface.withAlpha(0.96),
        bubbleStrong: isDark ? surfaceContainerHighest.withAlpha(0.88) : surfaceVariant,
        border: outlineVariant.withAlpha(isDark ? 0.42 : 0.55),
        scrim: LiveStatusPalette.mediaScrim.withAlpha(isDark ? 0.78 : 0.52),
        primaryText: onBackground,
        secondaryText: onSurfaceVariant,
        tertiaryText: onSurfaceVariant,
        onAccent: onPrimary
    )
}

extension LiveChromePalette {
    var backgroundBrushColors: [ProfileChromeColor] { [backgroundTop, backgroundBottom] }
}