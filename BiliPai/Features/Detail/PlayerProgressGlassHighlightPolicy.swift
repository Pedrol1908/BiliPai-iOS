import Foundation

/// 上游 video/ui/overlay/PlayerProgressGlassHighlight.kt 的 Swift 对照：玻璃播放器轨道高光（不增加背景采样，不改变轨道尺寸和触摸区域）。
struct PlayerProgressGlassHighlightSpec {
    var strokeWidthDp: Float = 0.65
    var bevelDp: Float = 0.6
    var rimAlpha: Float = 0.7
    var fallbackGradientStops: [(Float, Float)] = [(0, 0.5), (0.5, 0.08), (1, 0.22)]
    var usesRuntimeShaderWhenAvailable: Bool = true
}

func createPlayerProgressGlassHighlightSpec(glassEnabled: Bool) -> PlayerProgressGlassHighlightSpec? {
    glassEnabled ? PlayerProgressGlassHighlightSpec() : nil
}

/// 轨道高度不超过画布高度，非正高度/宽度不绘制。
func resolvePlayerProgressGlassDrawRect(canvasWidth: Float, canvasHeight: Float, trackHeight: Float, strokeWidth: Float) -> (top: Float, height: Float, width: Float)? {
    let height = min(trackHeight, canvasHeight)
    if height <= 0 || canvasWidth <= 0 { return nil }
    let top = (canvasHeight - height) / 2
    return (top, height, canvasWidth)
}

func shouldDrawPlayerProgressGlassFallback(canvasWidth: Float, height: Float, strokeWidthPx: Float) -> Bool {
    canvasWidth > strokeWidthPx && height > strokeWidthPx
}