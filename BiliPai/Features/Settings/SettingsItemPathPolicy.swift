import Foundation

/// 上游 settings/SettingsItemPath.kt 的 Swift 对照：设置项搜索路径（设置 / 根分类 / 页面 / 分组），用于搜索与深链定位。
struct SettingsItemPathInput: Equatable {
    var settingId: String
    var pageRaw: String
    var target: SettingsSearchTarget? = nil
    var sectionKey: String = ""
}

let SETTINGS_PATH_ROOT_TITLE = "设置"

/// 播放器诊断归“问题排查”，解码/评论/全屏手势归“播放设置”，其余按页面所属根分类标题。
func resolveSettingsItemOwnerTitle(pageRaw: String, target: SettingsSearchTarget?) -> String {
    let page = pageRaw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if page == "player_diagnostics" || page == "diagnostics" { return "问题排查" }
    if page == "video_decoder" || page == "decoder" || page == "comments_content" || page == "fullscreen_gesture" { return "播放设置" }
    if let category = SettingsRootCategoryPolicy.canonical(pageRaw) { return category.title }
    if let target = target, let category = SettingsRootCategoryPolicy.category(for: target) { return category.title }
    return pageRaw
}

private func settingsPathSectionTitle(_ key: String, input: SettingsItemPathInput) -> String? {
    switch key {
    case SettingsSearchFocusIds.PLAYBACK_DECODER: return "视频解码"
    case SettingsSearchFocusIds.PLAYBACK_SPEED: return "播放速度"
    case SettingsSearchFocusIds.PLAYBACK_MINI_PLAYER: return "小窗与后台"
    case SettingsSearchFocusIds.PLAYBACK_NETWORK: return "网络与画质"
    case SettingsSearchFocusIds.PLAYBACK_DATA_SAVER: return "省流量"
    case SettingsSearchFocusIds.PLAYBACK_DEBUG: return "播放器"
    case SettingsSearchFocusIds.PLAYBACK_INTERACTION: return "字幕与连播"
    case SettingsSearchFocusIds.PLAYBACK_COMMENTS: return "互动与评论"
    case SettingsSearchFocusIds.PLAYBACK_FULLSCREEN: return "全屏与手势"
    case "appearance_display_mode": return "界面与效果"
    case "navigation_behavior": return "导航行为"
    case "navigation_top_tabs": return "顶部标签"
    case "navigation_tablet": return "平板导航"
    case "custom_push_options": return "自定义推送"
    case "notification_live_updates": return "实时活动胶囊"
    case "diagnostics_options": return "应用日志"
    case "help_options": return input.settingId == "help.easter_egg_enabled" ? "使用与反馈" : "更新"
    default: return nil
    }
}

func resolveSettingsItemPath(_ item: SettingsItemPathInput) -> String {
    let owner = resolveSettingsItemOwnerTitle(pageRaw: item.pageRaw, target: item.target)
    let page: String?
    if item.pageRaw == "player_diagnostics" || item.pageRaw == "diagnostics" { page = "问题排查" }
    else if item.target == .playback { page = "播放设置" }
    else { page = nil }
    let key = settingsFocusKey(settingId: item.settingId, fallbackKey: item.sectionKey, section: item.sectionKey)
    let section = settingsPathSectionTitle(key, input: item)
    var parts: [String] = [SETTINGS_PATH_ROOT_TITLE]
    for candidate in [owner, page, section] {
        if let value = candidate, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !parts.contains(value) { parts.append(value) }
    }
    return parts.joined(separator: " / ")
}