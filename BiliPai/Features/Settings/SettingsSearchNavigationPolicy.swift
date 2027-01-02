import Foundation

/// 上游 settings/SettingsSearchNavigationPolicy.kt 的 Swift 对照：设置搜索结果 → 导航目标解析（特殊入口、场景条目与根分类回退）。
enum SettingsSearchTarget: String, Equatable {
    case appearance, homeFeed, animation, playback, bottomBar, permission, spacePrivacy, loginActivity, messageNotification, customPush, blockedList, plugins, settingsShare, webDavBackup, openSourceLicenses, tips, keyboardShortcuts, gamepadControl, interfaceTheme, playbackQuality, navigation, privacyPermission, dataBackup, gamepad, aboutSupport, fullscreenGesture, interactionComment, diagnostics
}

enum SettingsSearchNavResult: Equatable {
    case assistant
    case processMemory
    case performanceHistory
    case commentFraudHistory
    case themeSkins
    case category(String)
    case appearanceSettings
    case homeSettings
    case animationSettings
    case playbackSettings
    case bottomBarSettings
    case permissionSettings
    case spacePrivacySettings
    case loginActivitySettings
    case messageNotificationSettings
    case customPushSettings
    case blockedListSettings
    case pluginsSettings
    case settingsShare
    case webDavBackup
    case openSourceLicenses
    case tipsSettings
    case keyboardShortcutsSettings
    case gamepadControlSettings
    case section(detailId: String)
    case none
}

struct SettingsSearchResultInput: Equatable {
    var settingId: String
    var target: SettingsSearchTarget
    var focusId: String? = nil
    var page: String? = nil
    var sceneDetailFocusTarget: SettingsSearchTarget? = nil
    var sceneDetailFocusId: String? = nil
}

let SETTINGS_SEARCH_NAV_ASSISTANT_SETTING_ID = "assistant"
let PROCESS_MEMORY_SETTING_ID = "process_memory"
let SETTINGS_SEARCH_PERF_HISTORY_ID = "performance_history"

private let sceneSearchTargets: Set<SettingsSearchTarget> = [.fullscreenGesture, .interactionComment, .diagnostics]

private func settingsRootCategoryForTarget(_ target: SettingsSearchTarget) -> String? {
    switch target {
    case .appearance, .interfaceTheme: return "APPEARANCE_THEME"
    case .animation: return "ANIMATION_HAPTICS"
    case .playback, .playbackQuality: return "PLAYBACK_QUALITY"
    case .homeFeed: return "HOME_RECOMMENDATION"
    case .bottomBar, .navigation: return "NAVIGATION_INTERACTION"
    case .permission, .privacyPermission, .spacePrivacy, .blockedList, .loginActivity: return "PRIVACY_PERMISSION"
    case .dataBackup, .webDavBackup, .settingsShare, .openSourceLicenses: return "STORAGE_BACKUP"
    case .plugins: return "PLUGINS_EXTENSIONS"
    case .gamepadControl, .gamepad: return "GAMEPAD_CONTROL"
    case .tips, .keyboardShortcuts, .diagnostics, .aboutSupport: return "SYSTEM_ABOUT"
    case .messageNotification, .customPush: return "MESSAGE_NOTIFICATION"
    default: return nil
    }
}

func isSceneSettingsSearchTarget(_ target: SettingsSearchTarget) -> Bool {
    sceneSearchTargets.contains(target)
}

/// 解析父级导航目标；返回 nil 表示无父级。
func resolveSettingsSearchParent(_ result: SettingsSearchResultInput) -> SettingsSearchNavResult? {
    if result.settingId == SETTINGS_SEARCH_NAV_ASSISTANT_SETTING_ID { return .assistant }
    if result.settingId == PROCESS_MEMORY_SETTING_ID { return .processMemory }
    if result.settingId == SETTINGS_SEARCH_PERF_HISTORY_ID { return .performanceHistory }
    if result.settingId == "privacy.comment_fraud_history" { return .commentFraudHistory }
    if result.settingId == "appearance.theme_skins" { return .themeSkins }
    // 场景内具体条目已指定分类时，不再被通用入口映射到其他子页。
    if isSceneSettingsSearchTarget(result.target), let page = result.page { return .category(page) }
    if let detailTarget = result.sceneDetailFocusTarget {
        switch detailTarget {
        case .appearance: return .appearanceSettings
        case .homeFeed: return .homeSettings
        case .animation: return .animationSettings
        case .playback: return .playbackSettings
        case .bottomBar: return .bottomBarSettings
        default: break
        }
    }
    if isSceneSettingsSearchTarget(result.target), let category = settingsRootCategoryForTarget(result.target) { return .category(category) }
    switch result.target {
    case .appearance: return .appearanceSettings
    case .animation: return .animationSettings
    case .playback: return .playbackSettings
    case .bottomBar: return .bottomBarSettings
    case .permission: return .permissionSettings
    case .spacePrivacy: return .spacePrivacySettings
    case .loginActivity: return .loginActivitySettings
    case .messageNotification: return .messageNotificationSettings
    case .customPush: return .customPushSettings
    case .blockedList: return .blockedListSettings
    case .plugins: return .pluginsSettings
    case .settingsShare: return .settingsShare
    case .webDavBackup: return .webDavBackup
    case .openSourceLicenses: return .openSourceLicenses
    case .tips: return .tipsSettings
    case .keyboardShortcuts: return .keyboardShortcutsSettings
    case .gamepadControl: return .gamepadControlSettings
    default:
        if let category = settingsRootCategoryForTarget(result.target) { return .category(category) }
        return nil
    }
}

/// 仅当焦点详情存在且父级一致时返回 section；否则回退到父级。
func resolveSettingsSearchNavigation(_ result: SettingsSearchResultInput, resolveFocusId: (SettingsSearchResultInput) -> String? = { _ in nil }, resolveSection: (String, String) -> (parent: String, id: String)? = { _, _ in nil }) -> SettingsSearchNavResult {
    guard let parent = resolveSettingsSearchParent(result) else { return .none }
    guard let focus = result.focusId ?? resolveFocusId(result) else { return parent }
    let id = result.settingId.hasPrefix("legacy.") ? nil : result.settingId
    let detailId = (id ?? "") + "|" + focus
    guard let detail = resolveSection(id ?? "", focus) else { return parent }
    if case .category(let parentCategory) = parent, detail.parent == parentCategory { return .section(detailId: detailId) }
    return parent
}