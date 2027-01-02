import Foundation

/// 上游 video/ui/section/VideoPlayerZoomGestureModifier.kt 的 Swift 对照：视频播放器双指缩放（0.86..5.35 橡皮筋阻尼 0.35、1.0/5.0 磁吸回位与撞边、双指调速竞争阈值）。
let PLAYER_ZOOM_MIN_OVERSHOOT: Float = 0.86
let PLAYER_ZOOM_MAX_OVERSHOOT: Float = 5.35
let PLAYER_ZOOM_RUBBER_BAND_RESISTANCE: Float = 0.35

enum PlayerPinchDetentCueSpec: String, Equatable { case resetToOriginal = "RESET_TO_ORIGINAL", maxBoundary = "MAX_BOUNDARY" }

func applyPlayerPinchRubberBandScale(currentScale: Float, zoomFactor: Float) -> Float {
    let rawNext = currentScale * zoomFactor
    if rawNext < 1 {
        let damped: Float = currentScale < 1 ? currentScale + (rawNext - currentScale) * PLAYER_ZOOM_RUBBER_BAND_RESISTANCE : 1 - (1 - rawNext) * PLAYER_ZOOM_RUBBER_BAND_RESISTANCE
        return min(max(damped, PLAYER_ZOOM_MIN_OVERSHOOT), 1)
    }
    if rawNext > 5 {
        let damped: Float = currentScale > 5 ? currentScale + (rawNext - currentScale) * PLAYER_ZOOM_RUBBER_BAND_RESISTANCE : 5 + (rawNext - 5) * PLAYER_ZOOM_RUBBER_BAND_RESISTANCE
        return min(max(damped, 5), PLAYER_ZOOM_MAX_OVERSHOOT)
    }
    return rawNext
}

func shouldActivatePinchOverTwoFingerSpeed(pinchDeltaPx: Float, panDistancePx: Float, touchSlopPx: Float, speedCompeting: Bool) -> Bool {
    if !speedCompeting { return pinchDeltaPx >= touchSlopPx }
    return pinchDeltaPx >= touchSlopPx * 1.25 && pinchDeltaPx > panDistancePx * 0.75
}

struct PlayerPinchDetentHapticPolicyState: Equatable {
    var latchedAtOriginal: Bool = true
    var latchedAtMax: Bool = false

    init(initialScale: Float) {
        latchedAtOriginal = initialScale <= 1.06
        latchedAtMax = initialScale >= 4.82
    }

    mutating func update(previousScale: Float, newScale: Float) -> PlayerPinchDetentCueSpec? {
        guard previousScale.isFinite, newScale.isFinite else { return nil }
        if latchedAtOriginal && newScale >= 1.06 { latchedAtOriginal = false }
        if latchedAtMax && newScale <= 4.82 { latchedAtMax = false }
        if !latchedAtOriginal && previousScale > 1.0 && newScale <= 1.0 {
            latchedAtOriginal = true
            return .resetToOriginal
        }
        if !latchedAtMax && previousScale < 5.0 && newScale >= 5.0 {
            latchedAtMax = true
            return .maxBoundary
        }
        return nil
    }
}