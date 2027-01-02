import Foundation

/// 上游 video/ui/components/NativeDanmakuToggleButton.kt 的 Swift 对照：弹幕开关按钮状态（E803/E802 字形、开关态描述、激活/未激活着色、默认 22dp）。
let DANMAKU_TOGGLE_GLYPH_ON = "\u{E803}"
let DANMAKU_TOGGLE_GLYPH_OFF = "\u{E802}"

struct NativeDanmakuToggleButtonSpec: Equatable {
    var enabled: Bool
    var glyph: String
    var stateDescription: String
    var actionDescription: String
    var usesActiveTint: Bool
    var iconSizeDp: Float = 22
}

func resolveNativeDanmakuToggleButtonSpec(enabled: Bool, iconSizeDp: Float = 22) -> NativeDanmakuToggleButtonSpec {
    NativeDanmakuToggleButtonSpec(enabled: enabled, glyph: enabled ? DANMAKU_TOGGLE_GLYPH_ON : DANMAKU_TOGGLE_GLYPH_OFF, stateDescription: enabled ? "弹幕已开启" : "弹幕已关闭", actionDescription: enabled ? "关闭弹幕" : "开启弹幕", usesActiveTint: enabled, iconSizeDp: max(iconSizeDp, 0))
}

func toggledNativeDanmakuEnabled(_ enabled: Bool) -> Bool { !enabled }