import Foundation

/// 上游 video/ui/overlay/LiveDanmakuRenderPolicy.kt 的 Swift 对照：直播弹幕多窗口/渲染工作门控与显示区域安全钳制。
func shouldKeepLiveDanmakuActiveInMultiWindow(pageActive: Bool, lifecycleState: RenderLifecycleState, inMultiWindowPlayback: Bool) -> Bool {
    pageActive && inMultiWindowPlayback && lifecycleState != .background
}

func shouldRunLiveDanmakuRenderWork(pageActive: Bool, lifecycleState: RenderLifecycleState, isInPipMode: Bool, inMultiWindowPlayback: Bool, keepForReturn: Bool = false) -> Bool {
    if keepForReturn { return true }
    return VideoDanmakuRenderWorkPolicy.shouldRunDanmakuRenderWork(pageActive: pageActive, lifecycleState: lifecycleState, isInPipMode: isInPipMode, inMultiWindowPlayback: inMultiWindowPlayback)
}

func resolveSafeLiveDanmakuDisplayArea(_ displayArea: Float) -> Float {
    displayArea.isFinite ? min(max(displayArea, 0.25), 1) : 1
}