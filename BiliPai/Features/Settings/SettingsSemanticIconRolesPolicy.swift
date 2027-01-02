import Foundation

/// 上游 settings/SettingsSemanticIconPolicy.kt 的 Swift 对照：设置语义图标角色（11 个触感场景与 41 个搜索目标到图标角色的映射、Telegram/Twitter 复用 OPEN_LINKS、Phosphor/原版字形二选一）。
let HAPTIC_SCENE_ICON_ROLE_MAP: [String: String] = [
    "CONTROLS": "HAPTIC_SCENE_CONTROLS", "NAVIGATION": "HAPTIC_SCENE_NAVIGATION", "MENUS": "HAPTIC_SCENE_MENUS",
    "ADJUSTMENT": "HAPTIC_SCENE_ADJUSTMENT", "LONG_PRESS": "HAPTIC_SCENE_LONG_PRESS", "TEXT": "HAPTIC_SCENE_TEXT",
    "PLAYER_GESTURES": "HAPTIC_SCENE_PLAYER_GESTURES", "PLAYER_SEEK": "HAPTIC_SCENE_PLAYER_SEEK",
    "VIDEO_ACTIONS": "HAPTIC_SCENE_VIDEO_ACTIONS", "REFRESH": "HAPTIC_SCENE_REFRESH", "RESULTS": "HAPTIC_SCENE_RESULTS",
]

func resolveHapticSceneIconRoleSpec(_ scene: String) -> String? { HAPTIC_SCENE_ICON_ROLE_MAP[scene] }

func resolveSettingsSearchTargetIconRoleSpec(_ target: String) -> String {
    switch target {
    case "TELEGRAM", "TWITTER", "OPEN_LINKS": return "OPEN_LINKS"
    default: return target
    }
}

func selectSettingsIconResourceSpec(glyphsArePhosphor: Bool, phosphor: Int, original: Int) -> Int {
    glyphsArePhosphor ? phosphor : original
}

func resolveSettingsIconFamilySpec(configuredGlyphs: String?) -> String {
    configuredGlyphs ?? "ORIGINAL"
}