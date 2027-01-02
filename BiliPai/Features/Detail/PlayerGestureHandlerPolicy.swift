import Foundation

/// 上游 video/ui/gesture/PlayerGestureHandler.kt 的 Swift 对照：播放器手势（左 30% 亮度 / 右 30% 音量 / 中间进度、纵向 0..1 钳制、20px 进度提交阈值）。
enum GestureModeSpec: String, Equatable { case brightness = "BRIGHTNESS", volume = "VOLUME", seek = "SEEK" }

func resolvePlayerGestureStartMode(offsetX: Float, screenWidth: Float) -> GestureModeSpec {
    if screenWidth <= 0 { return .seek }
    if offsetX < screenWidth * 0.3 { return .brightness }
    if offsetX > screenWidth * 0.7 { return .volume }
    return .seek
}

func resolvePlayerVerticalGestureValue(startValue: Float, dragAmountY: Float, screenHeight: Float) -> Float {
    guard screenHeight > 0 else { return min(max(startValue, 0), 1) }
    return min(max(startValue - dragAmountY / screenHeight, 0), 1)
}

func resolvePlayerSeekPreviewPosition(currentPositionMs: Int64, dragDeltaPx: Float, screenWidth: Float, durationMs: Int64) -> Int64 {
    guard screenWidth > 0, durationMs > 0 else { return max(currentPositionMs, 0) }
    let delta = Int64((dragDeltaPx / screenWidth) * Float(durationMs))
    return min(max(currentPositionMs + delta, 0), durationMs)
}

func shouldCommitPlayerGestureSeek(dragDeltaPx: Float, thresholdPx: Float = 20) -> Bool { abs(dragDeltaPx) > thresholdPx }