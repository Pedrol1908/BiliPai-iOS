import Foundation

/// 上游 settings/highlights/UpdateHighlightsHost.kt 的 Swift 对照：更新亮点图标映射（26 个 UpdateHighlightIcon 到图标名、空图标按 15 类动作回退与默认 AutoAwesome）。
let UPDATE_HIGHLIGHT_ICON_NAMES: [String: String] = [
    "SPEED": "speed", "CONTENT_CUT": "editNote", "CAST": "cast", "WIDGETS": "gridView",
    "AUTO_FIX_HIGH": "highQuality", "CLEANING_SERVICES": "deleteSweep", "PALETTE": "palette",
    "FAVORITE": "favoriteBorder", "DOWNLOAD": "download", "HEADPHONES": "headphones", "HISTORY": "history",
    "WATCH_LATER": "watchLater", "NOTIFICATIONS": "notifications", "PLAY_CIRCLE": "playCircle",
    "HOME": "home", "TUNE": "tune", "FOLDABLE_HINGE": "SEMANTIC:FOLDABLE_UNFOLD_EFFECT",
    "PREDICTIVE_BACK_GESTURE": "SEMANTIC:PREDICTIVE_BACK_GESTURE", "VIDEO_COMPANION": "SEMANTIC:VIDEO_COMPANION",
    "PLAYBACK_QUEUE": "SEMANTIC:AUTO_PLAY_NEXT", "CREATOR_PROFILE": "SEMANTIC:HOME_UP_AVATAR",
    "TOGGLE_SWITCH": "SEMANTIC:SWITCH_THUMB_MODE", "TRANSITION_CURVE": "SEMANTIC:CARD_TRANSITION_MOTION",
    "CHAPTER_SEGMENTS": "SEMANTIC:CHAPTER_DISPLAY", "NETWORK_SHIELD": "SEMANTIC:PERMISSION",
    "SEARCH": "SEMANTIC:PRIVACY_SEARCH_RECOMMENDATION", "SWIPE_COLLAPSE": "SEMANTIC:HOME_HEADER_COLLAPSE",
]

func resolveUpdateHighlightIconNameSpec(icon: String?, action: String?) -> String {
    if let icon = icon, let mapped = UPDATE_HIGHLIGHT_ICON_NAMES[icon] { return mapped }
    switch action {
    case "REVIEW_AGREEMENT": return "SEMANTIC:PERMISSION"
    case "OPEN_DONATE": return "favoriteBorder"
    case "OPEN_PLUGINS_SETTINGS": return "speed"
    case "OPEN_DOWNLOAD_LIST": return "download"
    case "OPEN_ICON_SETTINGS", "OPEN_APPEARANCE_SETTINGS", "OPEN_IMAGE_DISPLAY_SETTINGS", "PREVIEW_CMF": return "palette"
    case "OPEN_LISTEN_VIDEO": return "headphones"
    case "OPEN_PERSONAL_RECAP": return "history"
    case "OPEN_WATCH_LATER": return "watchLater"
    case "OPEN_CUSTOM_PUSH_SETTINGS": return "notifications"
    case "OPEN_PLAYBACK_SETTINGS", "OPEN_DECODER_SETTINGS": return "playCircle"
    case "OPEN_HOME_SETTINGS", "OPEN_BOTTOM_BAR_SETTINGS": return "home"
    case "OPEN_STORAGE_SETTINGS": return "deleteSweep"
    case "OPEN_SETTINGS": return "tune"
    default: return "autoAwesome"
    }
}

func updateHighlightGentleEaseOutSpec() -> (x1: Float, y1: Float, x2: Float, y2: Float) { (0.22, 1, 0.36, 1) }