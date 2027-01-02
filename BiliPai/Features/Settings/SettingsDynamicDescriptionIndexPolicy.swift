import Foundation

/// 上游 settings/SettingsDynamicDescriptionIndex.kt 的 Swift 对照：设置动态描述索引（按 settingId 返回随状态变化的描述，搜索不依赖开关状态；含列表型补充说明）。
let SETTINGS_DYNAMIC_DESCRIPTIONS: [String: String] = [
    "playback.video_page_story": "关闭后隐藏“竖屏”按钮，上滑全屏只看当前视频。启动刷视频不受影响。",
    "playback.listen_video_auto_resume": "应用启动后首次进入听视频时，自动播放上次的曲目。关闭后停留在列表，可自行选曲。",
    "playback.listen_video_visible_sections": "隐藏听歌页不需要的顶部分类（播放列表、专辑、歌手、本地），至少保留一个分类。",
    "playback.listen_video_default_section": "设置进入底部听歌页时默认展示的分类，仅从当前可见分类中选择。",
    "content.focus_viewing_hide_stats": "隐藏互动数字"
]

func resolveSettingsDynamicDescription(settingId: String) -> String? {
    SETTINGS_DYNAMIC_DESCRIPTIONS[settingId]
}

func resolveSettingsDynamicDescriptionForSearch(settingId: String, fallback: String?) -> String? {
    if let dynamic = resolveSettingsDynamicDescription(settingId: settingId) { return dynamic }
    return fallback
}

func shouldIndexAllSupportedStatesForDescriptionSearch() -> Bool { true }