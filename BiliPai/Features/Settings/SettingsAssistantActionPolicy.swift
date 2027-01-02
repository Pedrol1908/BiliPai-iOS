import Foundation

/// 上游 settings/SettingsAssistantActionPolicy.kt 的 Swift 对照：设置助手动作（规范化设置键、开关动作标题与启停后果文案、插件权限校验与串行写入）。
struct SettingsAssistantToggleActionSpec: Equatable {
    var canonicalSettingId: String
    var title: String
    var enableEffect: String
    var disableEffect: String
    var requiresPluginPermission: Bool
}

let SETTINGS_ASSISTANT_TOGGLE_ACTIONS: [SettingsAssistantToggleActionSpec] = [
    SettingsAssistantToggleActionSpec(canonicalSettingId: "playback.background_playback_enabled", title: "后台播放", enableEffect: "退出后继续播放音频", disableEffect: "退出后停止播放", requiresPluginPermission: false),
    SettingsAssistantToggleActionSpec(canonicalSettingId: "playback.stop_playback_on_exit", title: "退出时停止播放", enableEffect: "退出后停止播放", disableEffect: "退出后继续播放", requiresPluginPermission: false)
]

func resolveSettingsAssistantToggleAction(settingId: String) -> SettingsAssistantToggleActionSpec? {
    SETTINGS_ASSISTANT_TOGGLE_ACTIONS.first { $0.canonicalSettingId == settingId }
}

func shouldAuthorizeSettingsAssistantAction(spec: SettingsAssistantToggleActionSpec, grantedPermissions: Set<String>) -> Bool {
    !spec.requiresPluginPermission || grantedPermissions.contains("settings.write")
}