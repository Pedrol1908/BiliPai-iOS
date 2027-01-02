import Foundation

/// 上游 video/ui/section/VideoDanmakuRenderSurface.kt 的 Swift 对照：弹幕渲染表面规格（按 manager 与独立 Surface 重建；被动覆盖层、视口、全屏字号、暂停保留帧、亮度、目标帧率、可见性）。
struct VideoDanmakuRenderSurfaceSpec: Equatable {
    var viewportWidth: Float
    var viewportHeight: Float
    var useFullscreenTextSize: Bool
    var renderingPaused: Bool
    var preserveFrameOnPause: Bool
    var brightnessFactor: Float
    var useIndependentSurface: Bool
    var surfaceVisible: Bool
    var targetFrameRateHz: Float
    var passiveOverlay: Bool = true
}

func resolveVideoDanmakuRenderSurfaceSpec(viewportWidth: Float, viewportHeight: Float, useFullscreenTextSize: Bool, renderingPaused: Bool, preserveFrameOnPause: Bool, brightnessFactor: Float, useIndependentSurface: Bool, surfaceVisible: Bool, targetFrameRateHz: Float) -> VideoDanmakuRenderSurfaceSpec {
    VideoDanmakuRenderSurfaceSpec(viewportWidth: max(viewportWidth, 0), viewportHeight: max(viewportHeight, 0), useFullscreenTextSize: useFullscreenTextSize, renderingPaused: renderingPaused, preserveFrameOnPause: preserveFrameOnPause, brightnessFactor: min(max(brightnessFactor, 0), 2), useIndependentSurface: useIndependentSurface, surfaceVisible: surfaceVisible, targetFrameRateHz: max(targetFrameRateHz, 0))
}

func shouldRebuildVideoDanmakuRenderView(managerChanged: Bool, independentSurfaceChanged: Bool) -> Bool { managerChanged || independentSurfaceChanged }
func shouldDrawVideoDanmakuWhenHiddenOrPaused(surfaceVisible: Bool, renderingPaused: Bool, preserveFrameOnPause: Bool) -> Bool {
    guard surfaceVisible else { return false }
    if renderingPaused { return preserveFrameOnPause }
    return true
}