import Foundation

/// 上游 video/ui/components/PlayerFeedbackGlass.kt 的 Swift 对照：播放手势反馈玻璃胶囊（仅在液态玻璃 + 组件动效开 + 未降低动效时滚动数字；固定排布与无障碍描述）。
struct PlayerFeedbackGlassSpec: Equatable {
    var visible: Bool
    var liquidGlassEnabled: Bool
    var componentMotionEnabled: Bool
    var reduceMotion: Bool
    var usesRollingDigit: Bool
    var usesGestureGlassPopupSurface: Bool
    var clearsSemanticsToDescription: Bool = true
}

func resolvePlayerFeedbackGlassSpec(visible: Bool, liquidGlassEnabled: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> PlayerFeedbackGlassSpec {
    let rolling = liquidGlassEnabled && componentMotionEnabled && !reduceMotion
    return PlayerFeedbackGlassSpec(visible: visible, liquidGlassEnabled: liquidGlassEnabled, componentMotionEnabled: componentMotionEnabled, reduceMotion: reduceMotion, usesRollingDigit: rolling, usesGestureGlassPopupSurface: liquidGlassEnabled)
}

func resolvePlayerFeedbackGlassContentDescription(valueText: String) -> String {
    let trimmed = valueText.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "播放反馈" : trimmed
}