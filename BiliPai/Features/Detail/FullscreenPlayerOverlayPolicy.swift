import Foundation

/// 上游 video/ui/overlay/FullscreenPlayerOverlay.kt 的 Swift 对照：全屏播放覆盖层（顶部 96dp/底部 90dp 手势排除、0.12 屏高下滑退出阈值、快捷键映射、手势起点传入门控、横屏旋转等待 450ms 与 Android 16 大屏豁免）。
let VISIBLE_TOP_CONTROLS_GESTURE_EXCLUSION_HEIGHT_DP = 96
let VISIBLE_BOTTOM_CONTROLS_GESTURE_EXCLUSION_HEIGHT_DP = 90
let FULLSCREEN_SWIPE_EXIT_THRESHOLD_FRACTION: Float = 0.12
let FULLSCREEN_LANDSCAPE_WAIT_TIMEOUT_MS: Int64 = 450

enum FullscreenGestureModeSpec: String, Equatable {
    case none
    case brightness
    case volume
    case seek
    case swipeToExit
}

enum FullscreenShortcutKeySpec: String, Equatable {
    case space
    case left
    case right
    case escape
    case keyF
    case keyM
    case keyD
    case other
}

func resolveFullscreenVisibleBottomControlsGestureExclusionHeightDpSpec() -> Int {
    VISIBLE_BOTTOM_CONTROLS_GESTURE_EXCLUSION_HEIGHT_DP
}

func resolveFullscreenShortcutKeySpec(key: String) -> FullscreenShortcutKeySpec {
    switch key {
    case "Spacebar", "K": return .space
    case "DirectionLeft": return .left
    case "DirectionRight": return .right
    case "Escape": return .escape
    case "F", "Enter", "NumPadEnter": return .keyF
    case "M": return .keyM
    case "D": return .keyD
    default: return .other
    }
}

func resolveFullscreenPendingGestureSeekPositionSpec(currentPositionMs: Int64, pendingSeekPositionMs: Int64?, holdsTransitionPosition: (Int64, Int64) -> Bool) -> Int64? {
    guard let target = pendingSeekPositionMs else { return nil }
    return holdsTransitionPosition(currentPositionMs, target) ? target : nil
}

func shouldRebindFullscreenSurfaceOnResumeSpec(hasPlayerView: Bool, hasPlayer: Bool) -> Bool {
    hasPlayerView && hasPlayer
}

func resolveFullscreenOverlayExitRequestedOrientationSpec(originalRequestedOrientation: Int) -> Int {
    originalRequestedOrientation
}

func shouldStartFullscreenDragGestureSpec(gesturesEnabled: Bool, showControls: Bool, startY: Float, screenHeight: Float, statusBarExclusionZonePx: Float, visibleTopControlsHeightPx: Float, visibleBottomControlsHeightPx: Float, bottomEdgeExclusionZonePx: Float? = nil) -> Bool {
    if !gesturesEnabled || screenHeight <= 0 { return false }
    if startY < statusBarExclusionZonePx { return false }
    let rawBottomEdge = bottomEdgeExclusionZonePx ?? statusBarExclusionZonePx
    let clampedBottomEdge = min(max(rawBottomEdge, 0), screenHeight * 0.5)
    if startY >= screenHeight - clampedBottomEdge { return false }
    if !showControls { return true }
    let topControlsBottom = max(visibleTopControlsHeightPx, statusBarExclusionZonePx)
    let bottomControlsTop = max(screenHeight - max(visibleBottomControlsHeightPx, clampedBottomEdge), 0)
    return startY >= topControlsBottom && startY <= bottomControlsTop
}

func shouldWaitForFullscreenLandscapeRotationSpec(hasFullscreenExpansion: Bool, orientationIsLandscape: Bool, isInMultiWindowMode: Bool, usesInWindowFullscreen: Bool, isTabletopPosture: Bool, sdkInt: Int, smallestScreenWidthDp: Int, waitTimedOut: Bool = false) -> Bool {
    if !hasFullscreenExpansion || waitTimedOut { return false }
    if orientationIsLandscape { return false }
    if isInMultiWindowMode || usesInWindowFullscreen || isTabletopPosture { return false }
    if sdkInt >= 36 && smallestScreenWidthDp >= 600 { return false }
    return true
}