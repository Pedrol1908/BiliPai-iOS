import Foundation

/// 上游 settings/SettingsRootCategoryPolicy.kt 的 Swift 对照：设置根分类规范化、导航/搜索目标映射与根分类属性（复用已有 SettingsRootCategory 枚举）。
enum SettingsRootCategoryPolicy {
    static func canonical(_ raw: String) -> SettingsRootCategory? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().replacingOccurrences(of: "-", with: "_")
        switch value {
        case "appearance", "appearance_theme", "appearance_interaction", "appearance_display", "ui", "theme": return .appearanceTheme
        case "animation", "animation_haptics", "motion": return .animationHaptics
        case "playback", "playback_quality", "player": return .playbackQuality
        case "home", "home_recommendation", "home_feed": return .homeRecommendation
        case "navigation", "navigation_interaction", "bottom_bar", "bottom_bar_settings": return .navigationInteraction
        case "privacy", "privacy_permission", "permission", "privacy_permission_settings": return .privacyPermission
        case "storage", "storage_backup", "download", "backup": return .storageBackup
        case "plugins", "plugins_extensions", "plugin": return .pluginsExtensions
        case "gamepad", "gamepad_control", "controller": return .gamepadControl
        case "system", "system_about", "about", "support": return .systemAbout
        default:
            if let exact = SettingsRootCategory(rawValue: raw) { return exact }
            return nil
        }
    }

    static func searchTarget(for category: SettingsRootCategory) -> SettingsSearchTarget {
        switch category {
        case .appearanceTheme: return .interfaceTheme
        case .animationHaptics: return .animation
        case .playbackQuality: return .playbackQuality
        case .homeRecommendation: return .homeFeed
        case .navigationInteraction: return .navigation
        case .privacyPermission: return .privacyPermission
        case .storageBackup: return .dataBackup
        case .pluginsExtensions: return .plugins
        case .gamepadControl: return .gamepadControl
        case .systemAbout: return .aboutSupport
        case .other: return .diagnostics
        }
    }

    static func category(for target: SettingsSearchTarget) -> SettingsRootCategory? {
        switch target {
        case .interfaceTheme, .appearance: return .appearanceTheme
        case .animation: return .animationHaptics
        case .playback, .playbackQuality: return .playbackQuality
        case .homeFeed: return .homeRecommendation
        case .navigation, .bottomBar: return .navigationInteraction
        case .privacyPermission, .permission, .spacePrivacy, .blockedList, .loginActivity: return .privacyPermission
        case .dataBackup, .webDavBackup, .settingsShare, .openSourceLicenses: return .storageBackup
        case .plugins: return .pluginsExtensions
        case .gamepad, .gamepadControl: return .gamepadControl
        case .aboutSupport, .tips, .keyboardShortcuts, .diagnostics: return .systemAbout
        case .messageNotification, .customPush: return .other
        default: return nil
        }
    }

    /// 导航路由基名到根分类（用于设置搜索父级与平板双栏回退）。
    static func category(forNavRoute routeBase: String) -> SettingsRootCategory? {
        let route = routeBase.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if route == "settings" || route.isEmpty { return nil }
        let compact = route.replacingOccurrences(of: "_", with: "").replacingOccurrences(of: "-", with: "").replacingOccurrences(of: "/", with: "")
        if compact.contains("appearance") || compact.contains("theme") || compact.contains("skins") { return .appearanceTheme }
        if compact.contains("animation") || compact.contains("haptic") { return .animationHaptics }
        if compact.contains("playback") || compact.contains("player") || compact.contains("decoder") { return .playbackQuality }
        if compact.contains("home") || compact.contains("bottombar") { return .navigationInteraction }
        if compact.contains("privacy") || compact.contains("permission") || compact.contains("blocked") || compact.contains("loginactivity") { return .privacyPermission }
        if compact.contains("storage") || compact.contains("backup") || compact.contains("webdav") || compact.contains("download") { return .storageBackup }
        if compact.contains("plugin") { return .pluginsExtensions }
        if compact.contains("gamepad") { return .gamepadControl }
        if compact.contains("about") || compact.contains("tips") || compact.contains("keyboard") || compact.contains("diagnostic") || compact.contains("license") { return .systemAbout }
        if compact.contains("message") || compact.contains("push") || compact.contains("notification") { return .other }
        return nil
    }

    static func isSettingsRootRoute(_ routeBase: String) -> Bool {
        let route = routeBase.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return route == "settings" || route == "settings_root" || route == "settings/home"
    }

    static func orderedCategories() -> [SettingsRootCategory] {
        [.appearanceTheme, .animationHaptics, .playbackQuality, .homeRecommendation, .navigationInteraction, .privacyPermission, .storageBackup, .pluginsExtensions, .gamepadControl, .systemAbout]
    }

    static func categoryTitle(_ category: SettingsRootCategory) -> String { category.title }
    static func categorySubtitle(_ category: SettingsRootCategory) -> String { category.subtitle }
}