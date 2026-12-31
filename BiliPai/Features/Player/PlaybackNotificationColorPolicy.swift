import Foundation

/// 上游 video/player/PlaybackNotificationColorPolicy.kt 的 Swift 对照：播放通知 colorized 门控（Android 11+ 或深色下不启用）、深色判定与主色来源选择。
func shouldColorizePlaybackNotification(sdkInt: Int, darkTheme: Bool) -> Bool {
    sdkInt < 30 && !darkTheme
}

/// 主题模式为显式深色/浅色时直接决定；跟随系统时优先使用定时深色结果，否则取系统深色。
func isPlaybackNotificationDarkTheme(themeMode: String, darkThemeStyle: String, systemInDark: Bool, scheduledDarkTheme: Bool? = nil) -> Bool {
    switch themeMode.lowercased() {
    case "dark", "amoled", "_dark", "night": return true
    case "light", "_light", "day": return false
    default: break
    }
    if let scheduled = scheduledDarkTheme { return scheduled }
    return systemInDark
}

enum PlaybackNotificationColorSource: String, Equatable {
    case followWallpaper = "FOLLOW_WALLPAPER"
    case wallpaperRetoned = "WALLPAPER_RETONED"
    case custom = "CUSTOM"
    case defaultSeed = "DEFAULT"
}

struct PlaybackNotificationThemeSettings: Equatable {
    var md3ColorSource: PlaybackNotificationColorSource = .defaultSeed
    var seedPaletteStyleEnabled: Bool = false
    var roleOverridesEnabled: Bool = false
    var roleControlAccentHexLight: String = ""
    var roleControlAccentHexDark: String = ""
    var darkThemeStyle: String = "default"
    var seedHex: String = "FB7299"
}

/// 通知主色是播放强调色，独立于原生组件调色板：
/// - seedPaletteStyle 开启且跟随壁纸时直接使用壁纸主色（已含深色修正）；
/// - 壁纸重着色风格使用重着色主色；
/// - 自定义来源且开启角色覆盖时优先使用角色控制强调色；否则回退到生成主色/种子色。
func resolvePlaybackNotificationAccentHex(settings: PlaybackNotificationThemeSettings, darkTheme: Bool, wallpaperAccentHex: String? = nil, wallpaperSeedHex: String? = nil) -> String {
    let seed = settings.seedHex
    if settings.seedPaletteStyleEnabled {
        if settings.md3ColorSource == .followWallpaper, let accent = wallpaperAccentHex { return accent }
        return seed
    }
    if settings.md3ColorSource == .wallpaperRetoned {
        return seed
    }
    let generatedAccent = wallpaperAccentHex ?? seed
    let roleOverridesEnabled = settings.roleOverridesEnabled && settings.md3ColorSource == .custom
    if roleOverridesEnabled {
        let roleHex = darkTheme ? settings.roleControlAccentHexDark : settings.roleControlAccentHexLight
        if !roleHex.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return roleHex }
    }
    return generatedAccent
}