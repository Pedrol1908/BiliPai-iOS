import Foundation

/// 上游 settings/SettingsAdditionalDirectory.kt 的 Swift 对照：设置附加目录（9 个附加 setting id、底部卡片移除/背景模式标签映射、官方振动轨/触感质感标题、附加设置条目与别名检索模型）。
let GRID_CUSTOMIZATION_SETTING_ID = "appearance.grid_column_customization_enabled"
let GRID_SHARE_SETTING_ID = "appearance.grid_columns_shared_across_pages"
let GRID_COMPACT_SETTING_ID = "appearance.grid_column_count_compact"
let GRID_WIDE_PORTRAIT_SETTING_ID = "appearance.grid_column_count_wide_portrait"
let PROGRESSIVE_BLUR_RENDERER_SETTING_ID = "animation.progressive_blur_renderer"
let CARD_REMOVAL_DISSOLVE_SETTING_ID = "animation.card_removal_dissolve_enabled"
let SETTINGS_ADDITIONAL_DIR_ASSISTANT_SETTING_ID = "settings.ai_assistant"
let HAPTIC_TEXTURE_SETTING_ID = "animation.haptic_texture"
let OFFICIAL_VIBRATION_TRACK_SETTING_ID = "animation.official_vibration_track_enabled"
let OFFICIAL_VIBRATION_TRACK_TITLE = "官方振动轨"
let HAPTIC_TEXTURE_TITLE = "触感质感"

struct AdditionalSettingDirectoryEntrySpec: Equatable {
    let settingId: String
    let title: String
    let page: String
    let sectionKey: String
    let aliases: [String]
    let target: String
    let openCategory: Bool
}

func cardRemovalDissolveModeLabelSpec(_ mode: String) -> String {
    switch mode {
    case "STANDARD": return "animation_speed_standard"
    case "QUICK": return "animation_speed_fast"
    case "OFF": return "animation_card_removal_dissolve_off"
    default: return "animation_speed_standard"
    }
}

func homeCardBackgroundModeLabelSpec(_ mode: String) -> String {
    switch mode {
    case "OFF": return "appearance_card_background_off"
    case "FOLLOW_IMAGE": return "appearance_card_background_follow"
    case "FIXED_BLUR": return "appearance_card_background_fixed"
    default: return "appearance_card_background_off"
    }
}

let ADDITIONAL_SETTING_DIRECTORY_SPEC: [AdditionalSettingDirectoryEntrySpec] = [
    AdditionalSettingDirectoryEntrySpec(settingId: SETTINGS_ADDITIONAL_DIR_ASSISTANT_SETTING_ID, title: "BiliPai AI", page: "PLUGINS_EXTENSIONS", sectionKey: "plugins", aliases: ["AI", "BiliPai AI", "AI助手", "AI 助手", "AI 设置助手", "问设置", "智能助手", "自由对话", "自定义提示词", "视频 AI", "模型配置", "AI 配置", "导入模型", "API Key", "Magpie", "CC Switch", "中转站", "Ollama", "LM Studio", "DeepSeek", "OpenAI", "Claude", "Anthropic", "Gemini", "OpenRouter", "Kimi", "Grok", "GLM", "通义千问", "硅基流动"], target: "PLUGINS", openCategory: true),
    AdditionalSettingDirectoryEntrySpec(settingId: "animation.pager_swipe_sensitivity", title: "左右滑动切页", page: "ANIMATION_HAPTICS", sectionKey: "animation_page", aliases: ["左右滑动", "滑动切页", "标签切换", "翻页灵敏度", "简介评论", "关闭滑动切页"], target: "ANIMATION", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.ui_style", title: "界面风格", page: "APPEARANCE_THEME", sectionKey: "appearance_display_mode", aliases: ["Material 3", "MD3", "Miuix", "澎湃", "UI style"], target: "APPEARANCE", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "content.focus_viewing_hide_stats", title: "专注观赏（隐藏互动数字）", page: "HOME_RECOMMENDATION", sectionKey: "home_options", aliases: ["隐藏点赞数", "隐藏播放量", "Focus viewing"], target: "HOME_FEED", openCategory: true),
    AdditionalSettingDirectoryEntrySpec(settingId: "glass.dock_motion_style", title: "玻璃底栏动画", page: "ANIMATION_HAPTICS", sectionKey: "animation_glass", aliases: [], target: "ANIMATION", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "glass.popup_motion_style", title: "玻璃菜单动画", page: "ANIMATION_HAPTICS", sectionKey: "animation_glass", aliases: [], target: "ANIMATION", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "glass.popup_palette", title: "玻璃弹窗配色", page: "ANIMATION_HAPTICS", sectionKey: "animation_glass", aliases: [], target: "ANIMATION", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "playback.nearby_handoff", title: "附近接力", page: "PLAYBACK_QUALITY", sectionKey: "playback_nearby", aliases: [], target: "PLAYBACK", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "animation.app_navigation_settings.liquid_indicator_wobble_enabled", title: "液态玻璃指示器甩尾", page: "ANIMATION_HAPTICS", sectionKey: "animation_glass", aliases: [], target: "ANIMATION", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.theme_role_overrides.enabled", title: "高级配色", page: "APPEARANCE_THEME", sectionKey: "appearance_theme", aliases: [], target: "APPEARANCE", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.splash_random_enabled", title: "随机展示开屏壁纸", page: "APPEARANCE_THEME", sectionKey: "appearance_splash", aliases: [], target: "APPEARANCE", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.splash_icon_animation_enabled", title: "开屏图标动画", page: "APPEARANCE_THEME", sectionKey: "appearance_splash", aliases: [], target: "APPEARANCE", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: GRID_CUSTOMIZATION_SETTING_ID, title: "自定义列表列数", page: "HOME_RECOMMENDATION", sectionKey: "home_list", aliases: [], target: "HOME_FEED", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: GRID_SHARE_SETTING_ID, title: "跨页面共用列数", page: "HOME_RECOMMENDATION", sectionKey: "home_list", aliases: [], target: "HOME_FEED", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: GRID_COMPACT_SETTING_ID, title: "窄屏默认列数", page: "HOME_RECOMMENDATION", sectionKey: "home_list", aliases: [], target: "HOME_FEED", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.pinch_to_change_grid_columns_enabled", title: "双指缩放调整列数", page: "HOME_RECOMMENDATION", sectionKey: "home_list", aliases: [], target: "HOME_FEED", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.home_hero_carousel_enabled", title: "首页顶部轮播封面", page: "HOME_RECOMMENDATION", sectionKey: "home_wallpaper", aliases: [], target: "HOME_FEED", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.home_hero_carousel_autoplay_enabled", title: "轮播默认播放", page: "HOME_RECOMMENDATION", sectionKey: "home_wallpaper", aliases: [], target: "HOME_FEED", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.show_pgc_timeline", title: "追番时间表", page: "HOME_RECOMMENDATION", sectionKey: "home_recommendation", aliases: [], target: "HOME_FEED", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: "appearance.is_header_collapse_enabled", title: "首页顶栏显示", page: "NAVIGATION_INTERACTION", sectionKey: "navigation_interaction", aliases: [], target: "APPEARANCE", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: OFFICIAL_VIBRATION_TRACK_SETTING_ID, title: OFFICIAL_VIBRATION_TRACK_TITLE, page: "ANIMATION_HAPTICS", sectionKey: "animation_page", aliases: [], target: "ANIMATION", openCategory: false),
    AdditionalSettingDirectoryEntrySpec(settingId: HAPTIC_TEXTURE_SETTING_ID, title: HAPTIC_TEXTURE_TITLE, page: "ANIMATION_HAPTICS", sectionKey: "animation_page", aliases: [], target: "ANIMATION", openCategory: false),
]

func matchesAdditionalSettingQuerySpec(entry: AdditionalSettingDirectoryEntrySpec, query: String) -> Bool {
    let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if q.isEmpty { return false }
    if entry.settingId.lowercased().contains(q) { return true }
    if entry.title.lowercased().contains(q) { return true }
    return entry.aliases.contains { $0.lowercased().contains(q) }
}