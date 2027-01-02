import Foundation

/// 上游 screenshot/AppScreenshotGestureDetector.kt 的 Swift 对照：应用内截图手势（右上角双指长按/三指手势；热区 96dp、三指间距 96dp、每手势只触发一次、blocked 禁用）。
let SCREENSHOT_GESTURE_HOT_ZONE_DP: Float = 96
let SCREENSHOT_THREE_FINGER_DISTANCE_DP: Float = 96
let SCREENSHOT_TWO_FINGER_LONG_PRESS_MS: Int64 = 600

func isInScreenshotHotZone(x: Float, y: Float, screenWidth: Float, screenHeight: Float, hotZoneSizePx: Float = SCREENSHOT_GESTURE_HOT_ZONE_DP) -> Bool {
    x >= screenWidth - hotZoneSizePx && x <= screenWidth && y >= 0 && y <= hotZoneSizePx
}

func shouldTriggerScreenshotCapture(enabled: Bool, blocked: Bool, mode: AppScreenshotGestureMode, pointerCount: Int, triggeredInCurrentGesture: Bool, pressDurationMs: Int64, maxFingerDistancePx: Float, density: Float) -> Bool {
    if !enabled || blocked || triggeredInCurrentGesture || mode == .disabled { return false }
    if mode == .topRightTwoFingerLongPress {
        return pointerCount == 2 && pressDurationMs >= SCREENSHOT_TWO_FINGER_LONG_PRESS_MS
    }
    if mode == .threeFingerSwipeDown {
        return pointerCount == 3 && maxFingerDistancePx >= SCREENSHOT_THREE_FINGER_DISTANCE_DP * max(density, 0)
    }
    return false
}

func shouldBlockScreenshotGestureWhileCaptureInProgress(captureInProgress: Bool) -> Bool { captureInProgress }