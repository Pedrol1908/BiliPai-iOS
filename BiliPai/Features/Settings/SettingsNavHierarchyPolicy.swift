import Foundation

/// 上游 SettingsNavHierarchyPolicy.kt 的 Swift 对照：设置路由子树/层级深度/父路由/分类归属与 iOS push-pop 过渡判定。
let SETTINGS_ROUTE_BASE = "settings"
let SETTINGS_CATEGORY_ROUTE_BASE = "settings_category"
let SETTINGS_NAV_HIERARCHY_ROUTE_BASE = "settings_search"
private let MAIN_HOST_ROUTE_BASE = "main_host"

let SETTINGS_SUBTREE_ROUTE_BASES: Set<String> = [
    SETTINGS_ROUTE_BASE, SETTINGS_CATEGORY_ROUTE_BASE, "settings_assistant", SETTINGS_NAV_HIERARCHY_ROUTE_BASE, "settings_section", "appearance_settings", "home_settings", "icon_settings", "animation_settings", "playback_settings", "permission_settings", "space_privacy_settings", "login_activity_settings", "message_notification_settings", "custom_push_settings", "plugins_settings", "builtin_plugin_settings", "json_plugin_editor", "plugin_skin_catalog", "content_filter_history", "js_plugin", "external_media", "bottom_bar_settings", "settings_share", "webdav_backup", "tips_settings", "keyboard_shortcuts_settings", "gamepad_control_settings", "blocked_list_settings", "comment_fraud_history_settings", "open_source_licenses", "process_memory", "performance_history",
]

private let SETTINGS_DEPTH2_ROUTE_BASES: Set<String> = [
    "appearance_settings", "home_settings", "animation_settings", "playback_settings", "permission_settings", "space_privacy_settings", "login_activity_settings", "message_notification_settings", "blocked_list_settings", "comment_fraud_history_settings", "plugins_settings", "bottom_bar_settings", "settings_share", "webdav_backup", "tips_settings", "keyboard_shortcuts_settings", "gamepad_control_settings", "open_source_licenses", "process_memory", "performance_history",
]
private let SETTINGS_DEPTH3_ROUTE_BASES: Set<String> = ["settings_section", "icon_settings", "custom_push_settings", "builtin_plugin_settings", "json_plugin_editor", "plugin_skin_catalog", "content_filter_history", "js_plugin"]
private let SETTINGS_DEPTH4_ROUTE_BASES: Set<String> = ["external_media"]
private let SETTINGS_DIRECT_REACH_FROM_ROOT_CHILDREN: Set<String> = SETTINGS_DEPTH2_ROUTE_BASES
private let SETTINGS_DIRECT_REACH_PARENTS: Set<String> = [SETTINGS_ROUTE_BASE, "settings_assistant", SETTINGS_NAV_HIERARCHY_ROUTE_BASE, SETTINGS_CATEGORY_ROUTE_BASE]

private let SETTINGS_ROUTE_TO_CATEGORY: [String: SettingsRootCategory] = [
    "appearance_settings": .appearanceTheme, "home_settings": .homeRecommendation, "animation_settings": .animationHaptics, "icon_settings": .appearanceTheme, "bottom_bar_settings": .navigationInteraction, "playback_settings": .playbackQuality, "permission_settings": .privacyPermission, "space_privacy_settings": .privacyPermission, "login_activity_settings": .privacyPermission, "message_notification_settings": .privacyPermission, "custom_push_settings": .privacyPermission, "blocked_list_settings": .privacyPermission, "comment_fraud_history_settings": .privacyPermission, "settings_share": .storageBackup, "webdav_backup": .storageBackup, "plugins_settings": .pluginsExtensions, "builtin_plugin_settings": .pluginsExtensions, "json_plugin_editor": .pluginsExtensions, "plugin_skin_catalog": .pluginsExtensions, "content_filter_history": .pluginsExtensions, "js_plugin": .pluginsExtensions, "external_media": .pluginsExtensions, "gamepad_control_settings": .pluginsExtensions, "tips_settings": .systemAbout, "keyboard_shortcuts_settings": .systemAbout, "open_source_licenses": .systemAbout, "process_memory": .systemAbout, "performance_history": .systemAbout,
]

enum SettingsNavTransition: Equatable { case settingsIosPushPop }

private func normalizeSettingsRoute(_ route: String?) -> String? {
    guard let route else { return nil }
    let base = route.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? route
    let trimmed = base.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}

func isSettingsNavHierarchySubtreeRoute(_ routeBase: String?) -> Bool {
    guard let normalized = normalizeSettingsRoute(routeBase) else { return false }
    return SETTINGS_SUBTREE_ROUTE_BASES.contains(normalized)
}

func resolveSettingsNavDepth(routeBase: String?) -> Int {
    guard let normalized = normalizeSettingsRoute(routeBase) else { return -1 }
    if normalized == SETTINGS_ROUTE_BASE { return 0 }
    if normalized == SETTINGS_CATEGORY_ROUTE_BASE || normalized == "settings_assistant" || normalized == SETTINGS_NAV_HIERARCHY_ROUTE_BASE { return 1 }
    if SETTINGS_DEPTH2_ROUTE_BASES.contains(normalized) { return 2 }
    if SETTINGS_DEPTH3_ROUTE_BASES.contains(normalized) { return 3 }
    if SETTINGS_DEPTH4_ROUTE_BASES.contains(normalized) { return 4 }
    return -1
}

func resolveSettingsNavParentRoute(childRoute: String?) -> String? {
    guard let normalized = normalizeSettingsRoute(childRoute) else { return nil }
    if normalized == SETTINGS_ROUTE_BASE { return nil }
    if normalized == SETTINGS_CATEGORY_ROUTE_BASE || normalized == "settings_assistant" || normalized == SETTINGS_NAV_HIERARCHY_ROUTE_BASE { return SETTINGS_ROUTE_BASE }
    if normalized == "animation_settings" { return SETTINGS_ROUTE_BASE }
    if SETTINGS_DEPTH2_ROUTE_BASES.contains(normalized) { return SETTINGS_CATEGORY_ROUTE_BASE }
    if normalized == "icon_settings" { return "appearance_settings" }
    if normalized == "custom_push_settings" { return "message_notification_settings" }
    if ["builtin_plugin_settings", "json_plugin_editor", "plugin_skin_catalog", "content_filter_history", "js_plugin"].contains(normalized) { return "plugins_settings" }
    if normalized == "external_media" { return "js_plugin" }
    return nil
}

func resolveSettingsRootCategoryForRoute(routeBase: String?) -> SettingsRootCategory? {
    guard let normalized = normalizeSettingsRoute(routeBase) else { return nil }
    if normalized == SETTINGS_CATEGORY_ROUTE_BASE { return nil }
    return SETTINGS_ROUTE_TO_CATEGORY[normalized]
}

func isSettingsNavHierarchyTransition(parentRoute: String?, childRoute: String?) -> Bool {
    guard let parentRoute, let childRoute else { return false }
    if !isSettingsNavHierarchySubtreeRoute(childRoute) { return false }
    guard let normalizedParent = normalizeSettingsRoute(parentRoute), let normalizedChild = normalizeSettingsRoute(childRoute) else { return false }
    if normalizedChild == SETTINGS_ROUTE_BASE && !isSettingsNavHierarchySubtreeRoute(normalizedParent) { return true }
    if normalizedParent == "settings_assistant" && normalizedChild == "builtin_plugin_settings" { return true }
    if normalizedChild == "settings_section" {
        return SETTINGS_DIRECT_REACH_PARENTS.contains(normalizedParent) || SETTINGS_DEPTH2_ROUTE_BASES.contains(normalizedParent)
    }
    if normalizedParent == "settings_section" && normalizedChild == "icon_settings" { return true }
    if resolveSettingsNavParentRoute(childRoute: normalizedChild) == normalizedParent { return true }
    if SETTINGS_DIRECT_REACH_FROM_ROOT_CHILDREN.contains(normalizedChild) && SETTINGS_DIRECT_REACH_PARENTS.contains(normalizedParent) { return true }
    return false
}

func resolveSettingsNavPopTransition(fromRoute: String?, toRoute: String?, activeMainHostRoute: String? = nil) -> SettingsNavTransition? {
    if !isSettingsNavHierarchySubtreeRoute(fromRoute) { return nil }
    guard let normalizedTo = normalizeSettingsRoute(toRoute) else { return nil }
    let normalizedActive = normalizeSettingsRoute(activeMainHostRoute)
    let effectiveParentRoute: String?
    if normalizedTo == MAIN_HOST_ROUTE_BASE, let normalizedActive { effectiveParentRoute = normalizedActive }
    else { effectiveParentRoute = normalizedTo }
    if isSettingsNavHierarchyTransition(parentRoute: effectiveParentRoute, childRoute: fromRoute) { return .settingsIosPushPop }
    if normalizedTo == MAIN_HOST_ROUTE_BASE, let normalizedActive, isSettingsNavHierarchySubtreeRoute(normalizedActive) { return .settingsIosPushPop }
    return nil
}