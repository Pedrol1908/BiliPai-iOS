import Foundation

/// 上游 settings/ContentDisplayPreferencesUi.kt 的 Swift 对照：内容显示偏好（14 个设置键、图片质量档位、深色减亮与弹幕刷新率文案）。
let CONTENT_DISPLAY_LIST_QUALITY = "appearance.content_list_image_quality"
let CONTENT_DISPLAY_PREVIEW_QUALITY = "appearance.content_preview_image_quality"
let CONTENT_DISPLAY_DARK_DIM = "appearance.content_dark_image_dim"
let CONTENT_DISPLAY_PREVIEW_ROTATE_BUTTON = "appearance.content_preview_rotate_button"
let CONTENT_DISPLAY_PROFILE_PULL_EXPAND = "appearance.profile_space_pull_expand_full_image"
let CONTENT_DISPLAY_SCROLL_FEEDBACK = "animation.scroll_feedback_preset"
let CONTENT_DISPLAY_REMEMBER_PLAYER_ADJUSTMENTS = "playback.remember_player_adjustments"
let CONTENT_DISPLAY_ROTATION_SENSITIVITY = "playback.rotation_sensitivity"
let CONTENT_DISPLAY_PLAYER_CONTROLS_TIMEOUT = "playback.controls_timeout"
let CONTENT_DISPLAY_DANMAKU_REFRESH = "playback.danmaku_refresh_mode"
let CONTENT_DISPLAY_DYNAMIC_VISIBILITY_CHECK = "home.dynamic_visibility_check"
let CONTENT_DISPLAY_KEEP_RECOMMEND = "home.recommend_keep_old_content"
let CONTENT_DISPLAY_HOME_BACKGROUND_AUTO_REFRESH = "home.background_auto_refresh_minutes"

func contentDisplaySettingTitle(id: String) -> String? {
    switch id {
    case CONTENT_DISPLAY_LIST_QUALITY: return "列表图片质量"
    case CONTENT_DISPLAY_PREVIEW_QUALITY: return "大图预览质量"
    case CONTENT_DISPLAY_DARK_DIM: return "深色模式图片减亮"
    case CONTENT_DISPLAY_PREVIEW_ROTATE_BUTTON: return "大图预览旋转按钮"
    case CONTENT_DISPLAY_PROFILE_PULL_EXPAND: return "个人页下拉头像展开"
    case CONTENT_DISPLAY_SCROLL_FEEDBACK: return "滑动回弹手感"
    case CONTENT_DISPLAY_KEEP_RECOMMEND: return "刷新保留旧推荐"
    case CONTENT_DISPLAY_HOME_BACKGROUND_AUTO_REFRESH: return "后台返回自动刷新"
    case CONTENT_DISPLAY_REMEMBER_PLAYER_ADJUSTMENTS: return "播放器内调整保存方式"
    case CONTENT_DISPLAY_ROTATION_SENSITIVITY: return "旋转灵敏度"
    case CONTENT_DISPLAY_PLAYER_CONTROLS_TIMEOUT: return "播放控件显示时长"
    case CONTENT_DISPLAY_DANMAKU_REFRESH: return "播放时刷新率"
    case CONTENT_DISPLAY_DYNAMIC_VISIBILITY_CHECK: return "发布后检查动态可见性"
    default: return nil
    }
}

func contentDisplayQualityLabel(value: Int, preview: Bool) -> String {
    switch value {
    case 0: return preview ? "原图" : "跟随省流量模式"
    case 40: return "省流 · 40%"
    case 70: return "均衡 · 70%"
    case 90: return "清晰 · 90%"
    default: return "最高 · 100%"
    }
}

func contentDisplayDimLabel(value: Int) -> String { value == 0 ? "关闭" : "减亮 \(value)%" }

func contentDisplayDanmakuRefreshLabel(mode: Int) -> String {
    mode == 0 ? "省电 · 60 FPS" : "流畅 · 最高刷新率"
}