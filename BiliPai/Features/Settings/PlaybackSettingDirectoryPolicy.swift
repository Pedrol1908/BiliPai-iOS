import Foundation

/// 上游 settings/PlaybackSettingDirectory.kt 的 Swift 对照：设置目录（3 个固定设置键、按 setingId 列表查找/标题回退与 10 个常用键的中文标题映射）。
let COMMENT_BLOCK_SETTING_ID = "content.local_comment_block_enabled"
let AI_REPLY_FILTER_SETTING_ID = "content.hide_ai_replies"
let SUB_REPLY_STYLE_SETTING_ID = "playback.sub_reply_threaded_enabled"

let SETTINGS_DIRECTORY_TITLES: [String: String] = [
    COMMENT_BLOCK_SETTING_ID: "本地评论屏蔽",
    AI_REPLY_FILTER_SETTING_ID: "隐藏 AI 回复",
    SUB_REPLY_STYLE_SETTING_ID: "楼中楼样式",
    "navigation.phone_dock_placement": "底栏位置",
    "navigation.video_companion_enabled": "视频伴读",
    "animation.card_transition_enabled": "卡片转场动画",
    "animation.card_transition_motion": "卡片转场动效",
    "appearance.grid_column_count": "首页列数",
    "appearance.pinch_to_change_grid_columns_enabled": "双指调整列数",
    "appearance.video_card_open_up_space": "点击卡片进入 UP 空间",
]

func settingItemTitleSpec(_ settingId: String, fallback: String? = nil) -> String? {
    if let title = SETTINGS_DIRECTORY_TITLES[settingId] { return title }
    return fallback
}

func resolvePlaybackSettingAliasesSpec(settingId: String) -> [String] {
    [settingId, SETTINGS_DIRECTORY_TITLES[settingId] ?? settingId]
}