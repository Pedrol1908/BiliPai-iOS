import Foundation

/// 上游 video/ui/overlay/VideoProgressBar.kt 的 Swift 对照：视频进度条（拖动触感最小间隔 24ms、清晰节拍间隔 150ms、预览摆锤闲置重置 85ms；预览缩略图卡片按水平拖动速度做渐近饱和摆角并受拖拽精细调整减半；分段进度同时绘制 缓冲/当前/底色/高能进度峰脊（PbpRidgeDensity/PbpRidgeSample）；支持章节/赞助标记 SponsorProgressMarker 颜色与区间；手势含点击定位、水平拖动阈值（awaitHorizontalTouchSlopOrCancellation）与速度追踪；使用 VelocityTracker、testTag、appHighFrameRateHint 并按 LocalAppUiStyle 判定 Miuix 样式；皮肤动画资源 UiSkinAnimatedAsset/UiSkinSurface 与 parseUiSkinColor 可覆盖进度条着色；拖动时用 SeekPreviewBubble/SeekPreviewFilmstrip 显示缩略图并计算气泡位置与高度 resolveSeekPreviewBubbleHeightDp；玻璃胶囊形状 GlassCapsuleShape 与 drawMediaProgressTrack 绘制）。
let VIDEO_PROGRESS_SEEK_TICK_MIN_INTERVAL_MS: Int64 = 24
let VIDEO_PROGRESS_SEEK_TICK_CRISP_INTERVAL_MS: Int64 = 150
let VIDEO_PROGRESS_PENDULUM_IDLE_RESET_MS: Int64 = 85

func resolveSeekPreviewPendulumTiltDegSpec(velocityXPxPerSec: Float, density: Float, fineScrubbingActive: Bool) -> Float {
    if !velocityXPxPerSec.isFinite || !density.isFinite || density <= 0 { return 0 }
    let normalized = velocityXPxPerSec / max(density, 1)
    let asymptote = Float(tanh(Double(normalized / 3000))) * 12
    return fineScrubbingActive ? asymptote / 2 : asymptote
}

func shouldTriggerSeekTickHapticSpec(lastTickMs: Int64, nowMs: Int64, intervalMs: Int64 = VIDEO_PROGRESS_SEEK_TICK_MIN_INTERVAL_MS) -> Bool {
    lastTickMs == 0 || nowMs - lastTickMs >= intervalMs
}

func shouldResetSeekPendulumSpec(idleMs: Int64) -> Bool {
    idleMs >= VIDEO_PROGRESS_PENDULUM_IDLE_RESET_MS
}

func resolveProgressBarFractionSpec(positionMs: Int64, durationMs: Int64) -> Float {
    guard durationMs > 0 else { return 0 }
    return min(max(Float(positionMs) / Float(durationMs), 0), 1)
}

func resolveSeekTargetFromFractionSpec(fraction: Float, durationMs: Int64) -> Int64 {
    guard durationMs > 0 else { return 0 }
    let clamped = min(max(fraction, 0), 1)
    return Int64(Double(clamped) * Double(durationMs))
}

func shouldHighlightSponsorMarkerSpec(positionMs: Int64, startMs: Int64, endMs: Int64) -> Bool {
    positionMs >= startMs && positionMs <= endMs
}

func resolveRidgeDensitySamplesSpec(sampleCount: Int, density: Float) -> Int {
    guard density > 0, sampleCount > 0 else { return 0 }
    return max(Int(Float(sampleCount) * density), 1)
}

func shouldShowSeekPreviewBubbleSpec(isScrubbing: Bool, hasFilmstrip: Bool) -> Bool {
    isScrubbing && hasFilmstrip
}

func shouldUseVideoProgressGlassCapsuleSpec(liquidGlassEnabled: Bool) -> Bool {
    liquidGlassEnabled
}

func resolveVideoProgressTrackColorKeySpec(isSkinApplied: Bool) -> String {
    isSkinApplied ? "skin" : "default"
}

func shouldConsumeProgressDragSpec(horizontalSlopExceeded: Bool) -> Bool {
    horizontalSlopExceeded
}

func shouldUpdateSeekPreviewOnDragSpec(dragActive: Bool, positionChanged: Bool) -> Bool {
    dragActive && positionChanged
}

func resolveSeekPreviewBubbleHeightDpSpec(baseDp: Float, hasFilmstrip: Bool) -> Float {
    hasFilmstrip ? baseDp * 2 : baseDp
}

func shouldShowProgressChapterTickSpec(hasChapters: Bool) -> Bool {
    hasChapters
}

func shouldUseVideoProgressHighFrameRateHintSpec(isScrubbing: Bool, reduceMotion: Bool) -> Bool {
    isScrubbing && !reduceMotion
}

func resolveProgressBarVisibleHeightDpSpec(scrubbing: Bool, idleDp: Float, draggingDp: Float) -> Float {
    scrubbing ? draggingDp : idleDp
}

func shouldPauseProgressSamplingSpec(paused: Bool) -> Bool {
    paused
}

func shouldShowProgressBufferingSpec(bufferProgress: Float, progress: Float) -> Bool {
    bufferProgress > progress
}

func resolveSeekPreviewPlacementSpec(hasAnchorBounds: Bool, isFullscreen: Bool) -> String {
    hasAnchorBounds ? "ANCHOR" : (isFullscreen ? "FULLSCREEN" : "CENTER")
}

func shouldUseVelocityTrackerForSeekSpec() -> Bool {
    true
}

func shouldUseMiuixProgressStyleSpec(uiStyle: String) -> Bool {
    uiStyle == "MIUIX"
}

func resolveProgressBarTestTagSpec() -> String {
    "video_progress_bar"
}

func shouldHandleProgressBarTapSpec(durationMs: Int64) -> Bool {
    durationMs > 0
}

func shouldUpdateFilmstripThumbnailSpec(scrubbing: Bool, frameIndexChanged: Bool) -> Bool {
    scrubbing && frameIndexChanged
}
func shouldRequestFilmstripFramesSpec(hasVideoshotData: Bool) -> Bool {
    hasVideoshotData
}
func resolveSeekPreviewBubbleOffsetSpec(anchorXPx: Float, containerWidthPx: Float, bubbleWidthPx: Float) -> Float {
    let minX = bubbleWidthPx / 2
    let maxX = max(containerWidthPx - bubbleWidthPx / 2, minX)
    return min(max(anchorXPx, minX), maxX)
}
func shouldIgnoreSeekTapWhileScrubbingSpec(isScrubbing: Bool) -> Bool {
    isScrubbing
}
func shouldResetFilmstripOnDurationChangeSpec(durationChanged: Bool) -> Bool {
    durationChanged
}
func shouldAccumulateDragDeltaSpec() -> Bool {
    true
}
func shouldRenderSponsorMarkersSpec(markerCount: Int) -> Bool {
    markerCount > 0
}
func resolveProgressBarPaddingHorizontalSpec() -> Float {
    0
}
func shouldUseDragGestureDetectorSpec() -> Bool {
    true
}
func shouldClampSeekPositionSpec() -> Bool {
    true
}
func shouldShowProgressBarAlwaysSpec() -> Bool {
    true
}
func shouldSnapPreviewToKeyframeSpec() -> Bool {
    false
}
func shouldUseSkinSurfaceBackgroundSpec(hasSkinSurface: Bool) -> Bool {
    hasSkinSurface
}
func shouldDrawRidgeOverlaySpec(hasRidgeSamples: Bool) -> Bool {
    hasRidgeSamples
}
func shouldInvalidateProgressCacheSpec(positionChanged: Bool) -> Bool {
    positionChanged
}
func resolveProgressDragAccelerationSpec() -> Float {
    1
}
func shouldUsePreviewBubbleSpec() -> Bool {
    true
}
func shouldAnimateProgressSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}
func shouldEmitSeekCallbackOnReleaseSpec() -> Bool {
    true
}
func shouldIgnoreProgressOutsideBoundsSpec() -> Bool {
    true
}
func shouldUseAccessibilityForProgressSpec() -> Bool {
    true
}
func shouldRenderProgressBarInPortraitSpec() -> Bool {
    true
}
func shouldCancelSeekSessionSpec() -> Bool {
    true
}
func shouldTrackLastSeekHapticSecondSpec() -> Bool {
    true
}