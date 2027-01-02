import Foundation

/// 上游 video/ui/section/VideoPlayerSectionSuccessOverlay.kt 的 Swift 对照：播放成功态浮层门控（锁屏/手势/拖动/长按/控栏可见/起播首帧与画中画相关运行时摘要）。
struct VideoPlayerSuccessOverlaySpec: Equatable {
    var isScreenLocked: Bool
    var isSeeking: Bool
    var isLongPressing: Bool
    var longPressSpeedLocked: Bool
    var isBuffering: Bool
    var isFirstFrameRendered: Bool
    var showControls: Bool
    var showsOverlay: Bool
    var showsStartupLoading: Bool
}

func resolveVideoPlayerSuccessOverlaySpec(isScreenLocked: Bool, gestureActive: Bool, pendingSeekPositionMs: Int64?, isLongPressing: Bool, longPressSpeedLocked: Bool, isBuffering: Bool, startupLoadingCandidate: Bool, isFirstFrameRendered: Bool, showControls: Bool, danmakuEnabled: Bool) -> VideoPlayerSuccessOverlaySpec {
    let isSeeking = pendingSeekPositionMs != nil
    let suppressed = isScreenLocked || gestureActive || isSeeking || isLongPressing || longPressSpeedLocked
    return VideoPlayerSuccessOverlaySpec(isScreenLocked: isScreenLocked, isSeeking: isSeeking, isLongPressing: isLongPressing, longPressSpeedLocked: longPressSpeedLocked, isBuffering: isBuffering, isFirstFrameRendered: isFirstFrameRendered, showControls: showControls, showsOverlay: !suppressed && !isBuffering, showsStartupLoading: !suppressed && startupLoadingCandidate && !isFirstFrameRendered)
}