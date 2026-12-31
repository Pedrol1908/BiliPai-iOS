import Foundation

/// 上游 ThemePreferencePolicy.kt 的 Swift 对照：主题模式/AMOLED 样式、MD3 取色来源与自定义色值校验。
struct ThemePreferenceState: Equatable { let useDarkTheme: Bool; let useAmoledDarkTheme: Bool }
enum Md3ColorSource: String, CaseIterable {
    case followWallpaper = "FOLLOW_WALLPAPER"
    case wallpaperRetoned = "WALLPAPER_RETONED"
    case custom = "CUSTOM"
    var label: String { switch self { case .followWallpaper: return "跟随系统壁纸"; case .wallpaperRetoned: return "系统壁纸重新调色"; case .custom: return "自定义颜色" } }
}

enum ThemePreferencePolicy {
    static let legacyThemeModeAmoled = 3

    static func resolveThemeModePreference(themeModeValue: Int) -> AppThemeMode {
        switch themeModeValue {
        case AppThemeMode.followSystem.rawValue: return .followSystem
        case AppThemeMode.light.rawValue: return .light
        case AppThemeMode.dark.rawValue, legacyThemeModeAmoled: return .dark
        default: return .followSystem
        }
    }

    static func resolveDarkThemeStylePreference(darkThemeStyleValue: Int?, legacyThemeModeValue: Int?) -> DarkThemeStyle {
        if let value = darkThemeStyleValue { return DarkThemeStyle.fromValue(value) }
        if legacyThemeModeValue == legacyThemeModeAmoled { return .amoled }
        return .standard
    }

    static func resolveThemePreferenceState(themeMode: AppThemeMode, darkThemeStyle: DarkThemeStyle, systemInDark: Bool, scheduledDarkTheme: Bool? = nil) -> ThemePreferenceState {
        let useDark: Bool
        if let scheduledDarkTheme { useDark = scheduledDarkTheme }
        else { switch themeMode { case .followSystem: useDark = systemInDark; case .light: useDark = false; case .dark: useDark = true } }
        return ThemePreferenceState(useDarkTheme: useDark, useAmoledDarkTheme: useDark && darkThemeStyle == .amoled)
    }

    static func resolveMd3ColorSourcePreference(sourceValue: String?, legacyDynamicColorEnabled: Bool?) -> Md3ColorSource {
        if let sourceValue, let source = Md3ColorSource(rawValue: sourceValue) { return source }
        if legacyDynamicColorEnabled == false { return .custom }
        return .followWallpaper
    }

    private static func isHex(_ value: String) -> Bool { value.allSatisfy { $0.isHexDigit } }

    static func normalizeMd3CustomColorHex(rawValue: String?, fallback: String = "#007AFF") -> String {
        func normalized(_ raw: String) -> String? {
            var value = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            if value.hasPrefix("#") { value.removeFirst() }
            return value.count == 6 && isHex(value) ? "#\(value)" : nil
        }
        let normalizedFallback = normalized(fallback) ?? "#007AFF"
        guard let rawValue, let normalizedRaw = normalized(rawValue) else { return normalizedFallback }
        return normalizedRaw
    }

    static func isValidMd3CustomColorHex(rawValue: String?) -> Bool {
        guard let rawValue else { return false }
        var value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        return value.count == 6 && isHex(value)
    }
}