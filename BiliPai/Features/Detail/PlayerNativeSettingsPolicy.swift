import Foundation

/// 上游 video/ui/components/PlayerNativeSettings.kt 的 Swift 对照：播放器原生设置弹窗主题（顶部快捷位标题、原生控件时关闭玻璃、弹窗玻璃跟随开关）。
let PLAYER_TOP_SHORTCUT_TITLE = "顶部快捷位"

struct PlayerNativeMenuConfigSpec: Equatable {
    var nativeMiuixPopupsEnabled: Bool
    var liquidGlassEnabled: Bool
    var resolvedUiStyle: String
}

func resolvePlayerNativeMenuConfigCell(popupGlassEnabled: Bool, useNativeControls: Bool, requestedUiStyle: String = "MATERIAL3") -> PlayerNativeMenuConfigSpec {
    let glass = popupGlassEnabled && !useNativeControls
    return PlayerNativeMenuConfigSpec(nativeMiuixPopupsEnabled: false, liquidGlassEnabled: glass, resolvedUiStyle: glass ? "MATERIAL3" : requestedUiStyle)
}

func resolvePlayerNativeSettingsHostSpec(uiStyle: String, useNativeControls: Bool, topShortcutVisible: Bool, hasGlassSurface: Bool) -> String {
    "\(uiStyle)|\(useNativeControls ? "native" : "custom")|\(topShortcutVisible ? "shortcut" : "none")|\(hasGlassSurface ? "glass" : "solid")"
}