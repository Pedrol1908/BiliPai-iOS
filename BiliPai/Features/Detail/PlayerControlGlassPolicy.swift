import Foundation

/// 上游 video/ui/overlay/PlayerControlGlass.kt 的 Swift 对照：播放器控制玻璃（胶囊形胶囊尺寸、拖动位移、玻璃圆角、动效与无障碍降级、透明度）。
struct PlayerControlGlassSpec: Equatable {
    var usesGlass: Bool
    var capsuleSizeDp: Float
    var dragOffsetPx: Float
    var alpha: Float
    var cornerRadiusDp: Float
    var animatesDrag: Bool
}

func resolvePlayerControlGlassSpec(glassEnabled: Bool, liquidGlassEnabled: Bool, dragOffsetPx: Float, componentMotionEnabled: Bool, reduceMotion: Bool, lowBlurBudgetForced: Bool) -> PlayerControlGlassSpec {
    let usesGlass = glassEnabled && liquidGlassEnabled && !lowBlurBudgetForced
    return PlayerControlGlassSpec(usesGlass: usesGlass, capsuleSizeDp: 44, dragOffsetPx: dragOffsetPx, alpha: usesGlass ? 0.9 : 1, cornerRadiusDp: 22, animatesDrag: componentMotionEnabled && !reduceMotion)
}

func shouldConsumePlayerControlGlassDrag(dragOffsetPx: Float) -> Bool { abs(dragOffsetPx) > 4 }