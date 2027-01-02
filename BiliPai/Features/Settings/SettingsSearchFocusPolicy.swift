import Foundation

/// 上游 settings/SettingsSearchFocusPolicy.kt 的 Swift 对照：设置搜索焦点 ID 常量、滚动定位键与场景详情焦点解析。
struct SettingsSearchFocusIds {
    static let APPEARANCE_THEME = "appearance_theme"
    static let APPEARANCE_DISPLAY = "appearance_display"
    static let APPEARANCE_SPLASH = "appearance_splash"
    static let APPEARANCE_PERSONALIZATION = "appearance_personalization"
    static let APPEARANCE_TABLET = "appearance_tablet"
    static let HOME_OVERVIEW = "home_overview"
    static let PLAYBACK_DECODER = "playback_decoder"
    static let PLAYBACK_SPEED = "playback_speed"
    static let PLAYBACK_MINI_PLAYER = "playback_mini_player"
    static let PLAYBACK_GESTURE = "playback_gesture"
    static let PLAYBACK_DEBUG = "playback_debug"
    static let PLAYBACK_INTERACTION = "playback_interaction"
    static let PLAYBACK_COMMENTS = "playback_comments"
    static let PLAYBACK_FULLSCREEN = "playback_fullscreen"
    static let PLAYBACK_NETWORK = "playback_network"
    static let PLAYBACK_DATA_SAVER = "playback_data_saver"
    static let BOTTOM_BAR_BEHAVIOR = "bottom_bar_behavior"
    static let BOTTOM_BAR_START = "bottom_bar_start"
    static let BOTTOM_BAR_DISPLAY = "bottom_bar_display"
    static let BOTTOM_BAR_TOP_TABS = "bottom_bar_top_tabs"
    static let BOTTOM_BAR_SEARCH_TABS = "bottom_bar_search_tabs"
    static let BOTTOM_BAR_TABLET = "bottom_bar_tablet"
    static let BOTTOM_BAR_CURRENT = "bottom_bar_current"
    static let BOTTOM_BAR_AVAILABLE = "bottom_bar_available"
    static let ANIMATION_VISUAL_EFFECTS = "animation_visual_effects"
    static let ANIMATION_START = "animation_start"
}

let HOME_LIST_CARD_ITEMS = "home_list_card_items"
let HOME_LIST_REFRESH_ITEMS = "home_list_refresh_items"
let ANIMATION_GLASS_PREVIEW = "animation_glass_preview"
let ANIMATION_GLASS_HEADER = "animation_glass_header"
let ANIMATION_GLASS_SURFACES = "animation_glass_surfaces"

struct SettingsSearchFocusRequest: Equatable {
    var target: SettingsSearchTarget
    var focusId: String
    var token: Int64
    var settingId: String? = nil
    var query: String = ""
}

struct SettingsSceneDetailFocus: Equatable {
    var target: SettingsSearchTarget
    var focusId: String
}

private let settingsItemSectionKeys: [String: String] = [
    "playback.playback_cdn_preference": "playback_network_hub",
    "playback.resilient_video_buffer": "playback_network_hub",
    "playback.weak_network_degrade_prompt_enabled": "playback_network_hub",
    "appearance.dark_theme_schedule": "appearance_theme_color",
    "appearance.ui_style": "appearance_display_mode",
    "appearance.md3_color_source": "appearance_theme_color",
    "appearance.home_feed_card_style": "home_list",
    "appearance.compact_video_stats_on_cover": "home_list",
    "appearance.home_duration_style": "home_list",
    "appearance.full_video_card_content_visible": "home_list",
    "animation.haptic_feedback_enabled": "animation_page",
    "animation.page_transition_style": "animation_card",
    "animation.predictive_back_enabled": "animation_card"
]

private let bottomBarLegacyKeys: [String: String] = [
    "bottom_bar_behavior": SettingsSearchFocusIds.BOTTOM_BAR_BEHAVIOR,
    "bottom_bar_start": SettingsSearchFocusIds.BOTTOM_BAR_START,
    "bottom_bar_display": SettingsSearchFocusIds.BOTTOM_BAR_DISPLAY,
    "bottom_bar_top_tabs": SettingsSearchFocusIds.BOTTOM_BAR_TOP_TABS,
    "bottom_bar_search_tabs": SettingsSearchFocusIds.BOTTOM_BAR_SEARCH_TABS,
    "bottom_bar_tablet": SettingsSearchFocusIds.BOTTOM_BAR_TABLET
]

func resolveSettingsItemScrollKey(settingId: String?) -> String? {
    guard let id = settingId else { return nil }
    return settingsItemSectionKeys[id]
}

func resolveSettingsSectionFocusIndex(sectionKeys: [String], settingId: String?, fallbackKey: String) -> Int? {
    let itemKey = settingsFocusKey(settingId: settingId, fallbackKey: fallbackKey)
    return sectionKeys.firstIndex(of: itemKey)
}

/// 将搜索结果的设置 ID 映射到其所在分组中的焦点键。
func settingsFocusKey(settingId: String?, fallbackKey: String, section: String? = nil) -> String {
    if settingId == "playback.playback_cdn_preference" || settingId == "playback.resilient_video_buffer" || settingId == "playback.weak_network_degrade_prompt_enabled" {
        return "playback_network_hub"
    }
    var fallback = fallbackKey
    switch fallbackKey {
    case SettingsSearchFocusIds.PLAYBACK_GESTURE: fallback = SettingsSearchFocusIds.PLAYBACK_FULLSCREEN
    case SettingsSearchFocusIds.APPEARANCE_THEME: fallback = "appearance_display_mode_title"
    case SettingsSearchFocusIds.APPEARANCE_DISPLAY: fallback = "appearance_text_size_title"
    case SettingsSearchFocusIds.APPEARANCE_SPLASH, SettingsSearchFocusIds.APPEARANCE_PERSONALIZATION: fallback = "appearance_splash_icon_title"
    case SettingsSearchFocusIds.HOME_OVERVIEW: fallback = "home_list_title"
    case SettingsSearchFocusIds.ANIMATION_START, SettingsSearchFocusIds.ANIMATION_VISUAL_EFFECTS: fallback = "animation_glass_title"
    case "appearance.dark_theme_schedule": fallback = "appearance_theme_color"
    default:
        if let mapped = bottomBarLegacyKeys[fallbackKey] { fallback = mapped }
    }
    let sectionKey = section ?? (resolveSettingsItemScrollKey(settingId: settingId) ?? fallback)
    switch sectionKey {
    case "appearance_display_mode":
        switch settingId {
        case "appearance.app_orientation_policy", "appearance.hide_global_status_bar": return "appearance_screen"
        case "appearance.ui_style", nil: return sectionKey
        default: return "appearance_controls"
        }
    case "appearance_theme_color":
        return settingId == "appearance.md3_color_source" ? "appearance_display_mode" : sectionKey
    case "animation_card":
        let returnKeys = ["animation.app_navigation_settings.settings_container_morph_enabled", "animation.app_navigation_settings.miuix_transition_blur_enabled", "animation.predictive_back_enabled", "animation.page_transition_style", "animation.back_preview_progress", "animation.back_exit_direction", "animation.full_screen_swipe_back_enabled", "animation.video_free_drag_return_enabled"]
        return settingId.map { returnKeys.contains($0) } == true ? "animation_return" : sectionKey
    case "animation_page":
        if settingId == "animation.haptic_feedback_enabled" { return "animation_switches" }
        if settingId?.hasPrefix("animation.haptic_scene.") == true { return "animation_touch" }
        if settingId?.hasPrefix("animation.foldable_unfold_") == true { return "animation_fold" }
        return sectionKey
    case "home_list":
        let cardKeys = ["appearance.full_video_card_content_visible", "appearance.home_feed_card_style", "appearance.compact_video_stats_on_cover", "appearance.home_duration_style", "appearance.home_publish_time_visible", "appearance.home_up_avatars_visible", "appearance.home_up_badges_visible", "appearance.show_online_count"]
        if let id = settingId, cardKeys.contains(id) { return HOME_LIST_CARD_ITEMS }
        let refreshKeys = ["appearance.home_background_auto_refresh", "appearance.home_refresh_count", "appearance.home_refresh_tip_visible", "appearance.refresh_locator_button_visible", "appearance.refresh_locator_duration", "appearance.home_refresh_undo_visible"]
        if let id = settingId, refreshKeys.contains(id) { return HOME_LIST_REFRESH_ITEMS }
        return sectionKey
    default:
        return fallback
    }
}

func resolveSettingsSceneDetailFocus(target: SettingsSearchTarget, focusId: String) -> SettingsSceneDetailFocus {
    SettingsSceneDetailFocus(target: target, focusId: focusId)
}

func resolveSettingsFocusRequest(target: SettingsSearchTarget, focusId: String, token: Int64, settingId: String? = nil, query: String = "") -> SettingsSearchFocusRequest {
    SettingsSearchFocusRequest(target: target, focusId: focusId, token: token, settingId: settingId, query: query)
}