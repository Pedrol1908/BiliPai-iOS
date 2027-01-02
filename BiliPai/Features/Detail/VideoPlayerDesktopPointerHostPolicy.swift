import Foundation

/// 上游 video/ui/section/VideoPlayerDesktopPointerHost.kt 的 Swift 对照：桌面指针与滚轮（0.95 步进阈值/250ms 累积重置、横滚与 Shift 跳转 ±seekStep、音量上下与悬停唤醒 6px/250ms 门槛）。
let SCROLL_WHEEL_STEP_THRESHOLD: Float = 0.95
let SCROLL_WHEEL_ACCUMULATOR_RESET_MS: Int64 = 250

enum PlayerScrollWheelActionSpec: Equatable {
    case volumeUp
    case volumeDown
    case seekRelative(deltaMs: Int64)
}

func resolveVideoPlayerScrollWheelActionSpec(scrollDeltaX: Float, scrollDeltaY: Float, isShiftPressed: Bool, isFullscreen: Bool, isScreenLocked: Bool, isInPipMode: Bool, hasActiveSidePanelOrComposer: Bool, seekStepMs: Int64, allowSeek: Bool = true) -> PlayerScrollWheelActionSpec? {
    if !isFullscreen || isScreenLocked || isInPipMode || hasActiveSidePanelOrComposer { return nil }
    let absX = abs(scrollDeltaX)
    let absY = abs(scrollDeltaY)
    if absX < 0.01 && absY < 0.01 { return nil }
    if absX > absY {
        if !allowSeek { return nil }
        return .seekRelative(deltaMs: scrollDeltaX > 0 ? seekStepMs : -seekStepMs)
    }
    if isShiftPressed {
        if !allowSeek { return nil }
        return .seekRelative(deltaMs: scrollDeltaY > 0 ? -seekStepMs : seekStepMs)
    }
    return scrollDeltaY < 0 ? .volumeUp : .volumeDown
}

func shouldWakeControlsOnDesktopHoverMove(controlsVisible: Bool, isInPipMode: Bool, isScreenLocked: Bool, hasActiveSidePanelOrComposer: Bool, distancePx: Float, elapsedSinceLastWakeMs: Int64, minDistancePx: Float = 6, minIntervalMs: Int64 = 250) -> Bool {
    if controlsVisible || isInPipMode || isScreenLocked || hasActiveSidePanelOrComposer { return false }
    return distancePx >= minDistancePx && elapsedSinceLastWakeMs >= minIntervalMs
}

struct ScrollWheelStepAccumulatorSpec: Equatable {
    var accumulatedX: Float = 0
    var accumulatedY: Float = 0
    var lastEventTimeMs: Int64 = 0

    mutating func reset() { accumulatedX = 0; accumulatedY = 0; lastEventTimeMs = 0 }

    mutating func consumeSteps(scrollDeltaX: Float, scrollDeltaY: Float, eventTimeMs: Int64, threshold: Float = SCROLL_WHEEL_STEP_THRESHOLD, resetTimeoutMs: Int64 = SCROLL_WHEEL_ACCUMULATOR_RESET_MS) -> (stepsX: Float, stepsY: Float) {
        if lastEventTimeMs > 0 && eventTimeMs - lastEventTimeMs > resetTimeoutMs { reset() }
        lastEventTimeMs = eventTimeMs
        accumulatedX += scrollDeltaX
        accumulatedY += scrollDeltaY
        let stepsX = (accumulatedX / max(threshold, 0.01)).rounded(.towardZero)
        let stepsY = (accumulatedY / max(threshold, 0.01)).rounded(.towardZero)
        accumulatedX -= stepsX * threshold
        accumulatedY -= stepsY * threshold
        return (stepsX: stepsX, stepsY: stepsY)
    }
}