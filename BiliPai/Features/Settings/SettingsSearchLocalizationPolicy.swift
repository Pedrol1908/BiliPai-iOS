import Foundation

/// 上游 settings/SettingsSearchLocalization.kt 的 Swift 对照：设置搜索项标题本地化映射（settingId → 标题键；未知返回 nil；覆盖导航/助手/内存/评论屏蔽/动画等条目）。
let SETTINGS_SEARCH_TITLE_KEYS: [String: String] = [
    "navigation.phone_dock_placement": "navigation_dock_placement_title",
    "assistant.ai_assistant": "settings_ai_assistant_title",
    "diagnostics.process_memory": "process_memory_title",
    "comment.block": "comment_block_title",
    "comment.ai_reply_filter": "ai_reply_filter_title",
    "comment.sub_reply_style": "sub_reply_style_title",
    "animation.predictive_back_enabled": "animation_predictive_back_title",
    "animation.card_transition_enabled": "animation_title_card_transition",
    "animation.card_transition_method": "animation_card_transition_method_title",
    "animation.card_transition_motion": "animation_card_transition_motion_title",
    "animation.card_removal_dissolve": "animation_card_removal_dissolve_title",
    "animation.app_navigation_settings.settings_container_morph_enabled": "animation_settings_container_title",
    "animation.page_transition_style": "animation_back_title",
    "animation.back_preview_progress": "animation_back_preview_title",
    "animation.back_exit_direction": "animation_exit_direction_title",
    "animation.video_free_drag_return_enabled": "animation_title_video_free_drag_return"
]

func resolveSettingsSearchResultTitleKey(settingId: String) -> String? {
    SETTINGS_SEARCH_TITLE_KEYS[settingId.trimmingCharacters(in: .whitespacesAndNewlines)]
}

func resolveSettingsSearchLocalizedTitle(settingId: String, localized: (String) -> String) -> String? {
    guard let key = resolveSettingsSearchResultTitleKey(settingId: settingId) else { return nil }
    let text = localized(key).trimmingCharacters(in: .whitespacesAndNewlines)
    return text.isEmpty ? nil : text
}