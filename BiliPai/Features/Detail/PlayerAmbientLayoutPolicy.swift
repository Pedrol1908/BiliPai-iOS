import Foundation

/// 上游 video/ambient/PlayerAmbientLayout.kt 的 Swift 对照：环境光宿主复用、全屏不绘制内联光晕、内联播放器窗口坐标记录与无底部空白。
struct PlayerAmbientInlineBounds: Equatable {
    var x: Float = 0
    var y: Float = 0
    var width: Float = 0
    var height: Float = 0
}

struct PlayerAmbientPresentationState: Equatable {
    var hasPresentation: Bool = false
    var inlineBounds: PlayerAmbientInlineBounds? = nil
}

/// 已有上层宿主时直接复用，避免嵌套创建第二套环境光演示。
func shouldReuseSurroundingAmbientHost(hasPresentation: Bool) -> Bool { hasPresentation }

func shouldDrawInlinePlayerAmbientGlow(fullscreen: Bool) -> Bool { !fullscreen }

func resolvePlayerAmbientInlineBounds(originX: Float, originY: Float, width: Float, height: Float) -> PlayerAmbientInlineBounds {
    PlayerAmbientInlineBounds(x: originX, y: originY, width: max(width, 0), height: max(height, 0))
}

/// 已移除底部沉浸光与 48dp 预留槽位：播放器下缘直接衔接简介区。
func resolvePlayerAmbientBottomGutterDp() -> Int { 0 }
func shouldShowPlayerAmbientBottomScrim() -> Bool { false }