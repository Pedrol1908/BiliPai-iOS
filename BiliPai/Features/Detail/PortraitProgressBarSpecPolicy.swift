import Foundation

/// 上游 video/ui/overlay/PortraitProgressBar.kt 的 Swift 对照：竖屏底部进度条容器与细条进度条（触摸区高度 = 布局策略 touchAreaHeightDp × 全屏高度缩放，底部内边距同乘缩放；左右避让取 systemGestures 与 SeekEdgePadding 的并集；细条平时 2dp、拖动时 8dp 并显示时间；轨道底色白 0.3、缓冲白 0.55、进度白 0.9，圆角取布局策略；拖动无阈值相对/绝对按 ProgressScrubSession，本次拖动禁用精细与吸附；拖动结束提交进度 clamp 0..1，取消时仅在拖动中回调取消；点击按 touchX/宽度 换算目标毫秒并依次回调 seekStart/dragStart/dragUpdate/触感/finish/seek；duration<=0 不绑定手势；拖动时缩略图圆点尺寸取 draggingThumbSizeDp、空闲为 0；拖起/跨秒触感用 SeekTickHapticPolicy 与速度自适应节流；非拖动时重置拖动目标并通知摆锤控制器 onDragEnd；减少动效或组件动效关闭时降低高帧率提示）。
let PORTRAIT_PROGRESS_IDLE_TRACK_HEIGHT_DP: Float = 2
let PORTRAIT_PROGRESS_DRAGGING_TRACK_HEIGHT_DP: Float = 8
let PORTRAIT_PROGRESS_TRACK_BG_ALPHA: Float = 0.3
let PORTRAIT_PROGRESS_BUFFER_ALPHA: Float = 0.55
let PORTRAIT_PROGRESS_FILL_ALPHA: Float = 0.9

struct PortraitProgressBarLayoutPolicySpec: Equatable {
    let touchAreaHeightDp: Float
    let bottomPaddingDp: Float
    let idleTrackHeightDp: Float
    let draggingTrackHeightDp: Float
    let draggingThumbSizeDp: Float
    let trackCornerRadiusDp: Float
}

func resolvePortraitProgressTouchHeightPxSpec(layout: PortraitProgressBarLayoutPolicySpec, fullscreenHeightScale: Float) -> Float {
    layout.touchAreaHeightDp * fullscreenHeightScale
}

func resolvePortraitProgressBottomPaddingPxSpec(layout: PortraitProgressBarLayoutPolicySpec, fullscreenHeightScale: Float) -> Float {
    layout.bottomPaddingDp * fullscreenHeightScale
}

func resolvePortraitProgressBarHeightDpSpec(layout: PortraitProgressBarLayoutPolicySpec, isScrubbing: Bool) -> Float {
    isScrubbing ? layout.draggingTrackHeightDp : layout.idleTrackHeightDp
}

func resolvePortraitProgressThumbSizeDpSpec(layout: PortraitProgressBarLayoutPolicySpec, isScrubbing: Bool) -> Float {
    isScrubbing ? layout.draggingThumbSizeDp : 0
}

func shouldBindPortraitProgressGesturesSpec(durationMs: Int64) -> Bool {
    durationMs > 0
}

func resolvePortraitProgressDisplayFractionSpec(activePositionMs: Int64, durationMs: Int64, fallbackProgress: Float) -> Float {
    guard durationMs > 0 else { return fallbackProgress }
    let raw = Float(activePositionMs) / Float(durationMs)
    return min(max(raw, 0), 1)
}

func resolvePortraitProgressCommitProgressSpec(commitPositionMs: Int64, durationMs: Int64) -> Float {
    guard durationMs > 0 else { return 0 }
    return min(max(Float(commitPositionMs) / Float(durationMs), 0), 1)
}

func resolvePortraitProgressTapTargetMsSpec(touchX: Float, containerWidthPx: Float, durationMs: Int64) -> Int64 {
    guard containerWidthPx > 0, durationMs > 0 else { return 0 }
    let fraction = min(max(touchX / containerWidthPx, 0), 1)
    return Int64(Double(fraction) * Double(durationMs))
}

func shouldBindPortraitProgressTapSeekSpec(durationMs: Int64) -> Bool {
    durationMs > 0
}

func shouldResetPortraitDragTargetSpec(isScrubbing: Bool) -> Bool {
    !isScrubbing
}

func resolvePortraitProgressTrackColorsSpec() -> (background: Float, buffer: Float, fill: Float) {
    (PORTRAIT_PROGRESS_TRACK_BG_ALPHA, PORTRAIT_PROGRESS_BUFFER_ALPHA, PORTRAIT_PROGRESS_FILL_ALPHA)
}

func shouldUseHighFrameRateHintSpec(isScrubbing: Bool, reduceMotion: Bool) -> Bool {
    isScrubbing && !reduceMotion
}

func shouldCancelPortraitProgressDragSpec(dragInProgress: Bool) -> Bool {
    dragInProgress
}

func resolvePortraitProgressScrubRelativeDragSpec(relativeDragEnabled: Bool) -> Bool {
    relativeDragEnabled
}

func resolvePortraitProgressScrubUpdateConfigSpec() -> (fineScrubbingEnabled: Bool, snapAndOriginCancelEnabled: Bool) {
    (false, false)
}

func resolvePortraitProgressScrubUpdateAllowFineSpec() -> Bool {
    false
}

func resolvePortraitProgressEdgePaddingSpec(baseDp: Float) -> Float {
    baseDp
}

func shouldUseGlassCapsuleTrackSpec(glassHighlightAvailable: Bool) -> Bool {
    glassHighlightAvailable
}

func resolvePortraitProgressBufferClampSpec(bufferProgress: Float) -> Float {
    min(max(bufferProgress, 0), 1)
}

func resolvePortraitProgressDisplayProgressClampSpec(progress: Float) -> Float {
    min(max(progress, 0), 1)
}