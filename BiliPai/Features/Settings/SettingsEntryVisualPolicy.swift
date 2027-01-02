import Foundation

/// 上游 settings/SettingsEntryVisualPolicy.kt 的 Swift 对照：设置入口图标语义样式与配色（Miuix 七彩 / Material 3 中性）。
struct SettingsEntryVisual: Equatable {
    var iconName: String? = nil
    var iconTint: AppRGBA
    var iconSizeDp: Int = 20
}

enum SettingsEntryColorPalette {
    static let pink = AppRGBA(hex: 0xFF2D55)
    static let orange = AppRGBA(hex: 0xFF9500)
    static let blue = AppRGBA(hex: 0x007AFF)
    static let green = AppRGBA(hex: 0x34C759)
    static let purple = AppRGBA(hex: 0xAF52DE)
    static let teal = AppRGBA(hex: 0x5AC8FA)
    static let red = AppRGBA(hex: 0xFF3B30)
}

func resolveIosSettingsEntryTint(_ target: SettingsSearchTarget) -> AppRGBA {
    switch target {
    case .interfaceTheme, .appearance, .animation: return SettingsEntryColorPalette.pink
    case .homeFeed, .aboutSupport, .openSourceLicenses, .tips: return SettingsEntryColorPalette.orange
    case .navigation, .bottomBar, .dataBackup, .webDavBackup, .messageNotification, .customPush, .blockedList, .keyboardShortcuts: return SettingsEntryColorPalette.blue
    case .playback, .playbackQuality, .spacePrivacy, .loginActivity, .settingsShare, .gamepadControl, .gamepad: return SettingsEntryColorPalette.green
    case .fullscreenGesture, .privacyPermission, .plugins, .permission: return SettingsEntryColorPalette.purple
    case .interactionComment, .diagnostics: return SettingsEntryColorPalette.teal
    default: return SettingsEntryColorPalette.blue
    }
}

func resolveSettingsEntryVisual(target: SettingsSearchTarget, neutralColor: AppRGBA = AppRGBA(hex: 0x666666), colorful: Bool = false) -> SettingsEntryVisual {
    let tint = colorful ? resolveIosSettingsEntryTint(target) : neutralColor
    let iconName: String?
    switch target {
    case .interfaceTheme, .appearance: iconName = "palette"
    case .animation: iconName = "sparkles"
    case .playback, .playbackQuality: iconName = "play"
    case .homeFeed: iconName = "home"
    case .bottomBar, .navigation: iconName = "dock"
    case .permission, .privacyPermission, .spacePrivacy: iconName = "shield"
    case .loginActivity: iconName = "person"
    case .messageNotification, .customPush: iconName = "bell"
    case .blockedList: iconName = "nosign"
    case .plugins: iconName = "puzzle"
    case .settingsShare: iconName = "share"
    case .webDavBackup, .dataBackup: iconName = "cloud"
    case .openSourceLicenses: iconName = "doc"
    case .tips: iconName = "lightbulb"
    case .keyboardShortcuts: iconName = "keyboard"
    case .gamepadControl, .gamepad: iconName = "gamepad"
    case .fullscreenGesture: iconName = "expand"
    case .interactionComment: iconName = "chat"
    case .diagnostics: iconName = "wrench"
    case .aboutSupport: iconName = "info"
    default: iconName = "settings"
    }
    return SettingsEntryVisual(iconName: iconName, iconTint: tint, iconSizeDp: 20)
}