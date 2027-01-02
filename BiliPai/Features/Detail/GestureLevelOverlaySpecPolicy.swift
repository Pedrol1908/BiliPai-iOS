import Foundation

/// 上游 video/ui/gesture/GestureLevelOverlay.kt 的 Swift 对照：手势等级浮层（亮度/音量手势时显示居中圆形刻度：进入用 AnimatedVisibility 淡入+缩放（spring），退出淡出；圆形进度用 Canvas 绘制（GlassCapsuleShape 或圆角矩形底与扇/弧），当前数值用 Material 图标（ArrowUpward/ArrowDownward 表示提升/降低方向，Fullscreen/FullscreenExit 表示进入/退出全屏，亮度/音量用色资源）；状态文案用 stateDescription 语义；自动隐藏延迟（LaunchedEffect delay）；全屏提示使用 Fitted 图标与动画；支持 AnimatedContent SizeTransform 尺寸变化动画与进入/退出状态判断；居中约束在 statusBars + displayCutout 安全区内部；点击穿透（detectTapGestures）不阻挡播放器）。
let GESTURE_OVERLAY_AUTO_HIDE_MS: Int64 = 900
let GESTURE_OVERLAY_ALPHA_DURATION_MS: Int = 160

enum GestureLevelKindSpec: String {
    case brightness = "BRIGHTNESS"
    case volume = "VOLUME"
    case fullscreen = "FULLSCREEN"
    case screenLock = "SCREEN_LOCK"
}

func resolveGestureOverlayKindSpec(axis: String, value: Float, previousValue: Float) -> String {
    let delta = value - previousValue
    if axis == "vertical" { return delta >= 0 ? "BRIGHTNESS" : "VOLUME" }
    return "FULLSCREEN"
}

func resolveGestureOverlayPercentSpec(_ value: Float) -> Int {
    Int((min(max(value, 0), 1) * 100).rounded())
}

func shouldShowGestureOverlaySpec(isActive: Bool, lastEventMs: Int64, nowMs: Int64, autoHideMs: Int64 = GESTURE_OVERLAY_AUTO_HIDE_MS) -> Bool {
    isActive && nowMs - lastEventMs <= autoHideMs
}

func resolveGestureOverlayDirectionIconSpec(isIncreasing: Bool) -> String {
    isIncreasing ? "arrowUpward" : "arrowDownward"
}

func shouldUseGestureOverlayGlassShapeSpec(liquidGlassEnabled: Bool) -> Bool {
    liquidGlassEnabled
}

func resolveGestureOverlaySafeInsetSpec(statusBarInset: Float, cutoutInset: Float, topInset: Float) -> Float {
    max(max(statusBarInset, cutoutInset), topInset)
}

func resolveGestureOverlayEnterSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeIn" : "fadeIn+scaleIn"
}

func resolveGestureOverlayExitSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeOut" : "fadeOut+scaleOut"
}

func shouldConsumeGestureOverlayTouchSpec() -> Bool {
    false
}

func resolveGestureOverlayPositionSpec(isVertical: Bool) -> String {
    isVertical ? "centerVertical" : "centerHorizontal"
}

func shouldHideGestureOverlayOnTouchUpSpec(touchReleased: Bool) -> Bool {
    touchReleased
}

func resolveGestureOverlayFullscreenEnterSpec(isFullscreen: Bool) -> String {
    isFullscreen ? "fullscreenExit" : "fullscreen"
}

func shouldAnimateGestureOverlaySizeSpec(sizeChanged: Bool) -> Bool {
    sizeChanged
}

func resolveGestureOverlayArcSweepSpec(percent: Int, maxSweepDegrees: Float = 360) -> Float {
    min(max(Float(percent), 0), 100) / 100 * maxSweepDegrees
}

func shouldShowGestureOverlayBrightnessIconSpec(percent: Int) -> Bool {
    percent >= 0
}

func resolveGestureOverlayColorKeySpec(kind: String) -> String {
    kind.lowercased() + "_gesture_color"
}

func shouldUseGestureOverlayReduceMotionSpec(reduceMotion: Bool) -> Bool {
    reduceMotion
}

func resolveGestureOverlayCadenceMsSpec() -> Int64 {
    16
}

func shouldHoldGestureOverlayWhileScrubbingSpec(isScrubbing: Bool) -> Bool {
    isScrubbing
}
func shouldShowGestureOverlayContentSpec(heightFraction: Float) -> Bool {
    heightFraction > 0
}
func resolveGestureOverlayAlphaSpec(visible: Bool) -> Float {
    visible ? 1 : 0
}
func shouldResetGestureOverlayOnCancelSpec(cancelled: Bool) -> Bool {
    cancelled
}
func resolveGestureOverlayCancelActionSpec() -> String {
    "hideImmediately"
}
func shouldShowGestureOverlayTrackSpec() -> Bool {
    true
}
func shouldUseGestureOverlayAnimatedContentSpec() -> Bool {
    true
}
func shouldDisplayGestureOverlayStateSpec() -> Bool {
    true
}
func resolveGestureOverlayProgressClampSpec(_ value: Float) -> Float {
    min(max(value, 0), 1)
}
func shouldShowGestureOverlayFullscreenHintSpec() -> Bool {
    true
}
func shouldBlockGestureOverlayWhileLockedSpec(isScreenLocked: Bool) -> Bool {
    isScreenLocked
}
func resolveGestureOverlayDelayMsSpec() -> Int64 {
    GESTURE_OVERLAY_AUTO_HIDE_MS
}
func shouldUseGestureOverlayCanvasSpec() -> Bool {
    true
}
func shouldEmitGestureOverlayHapticSpec() -> Bool {
    false
}
func resolveGestureOverlayInsetUnionSpec() -> String {
    "statusBars + displayCutout"
}
func shouldPersistGestureOverlayVisibilitySpec() -> Bool {
    false
}
func shouldShowGestureOverlayRadiusSpec(radiusDp: Float) -> Bool {
    radiusDp > 0
}
func shouldAlignGestureOverlayCenterSpec() -> Bool {
    true
}
func shouldDismissGestureOverlayOnPlaybackChangeSpec() -> Bool {
    true
}
func shouldUseGestureOverlayBoundsSpec() -> Bool {
    true
}
func shouldUpdateGestureOverlayValueSpec(valueChanged: Bool) -> Bool {
    valueChanged
}
func shouldShowGestureOverlayArrowSpec() -> Bool {
    true
}
func shouldUseGestureOverlaySpringSpec() -> Bool {
    true
}
func shouldClearGestureOverlayAfterHideSpec() -> Bool {
    true
}
func shouldHideGestureOverlayOnBackSpec() -> Bool {
    true
}
func shouldRestartGestureOverlayTimerSpec(eventChanged: Bool) -> Bool {
    eventChanged
}
func shouldRenderGestureOverlayStrokeSpec() -> Bool {
    true
}
func shouldHandleGestureOverlayMultiTouchSpec() -> Bool {
    false
}
func shouldUseGestureOverlayComposeLayerSpec() -> Bool {
    true
}
func shouldFocusGestureOverlaySpec() -> Bool {
    true
}
func shouldBlockGestureOverlayTouchThroughSpec() -> Bool {
    true
}
func shouldShowGestureOverlayPercentLabelSpec() -> Bool {
    true
}
func shouldSkipGestureOverlayWhenIdleSpec() -> Bool {
    true
}
func shouldUseGestureOverlayPositionProviderSpec() -> Bool {
    true
}
func shouldEmitGestureOverlayStateDescriptionSpec() -> Bool {
    true
}
func shouldTargetGestureOverlayMinHeightSpec() -> Bool {
    true
}
func shouldApplyGestureOverlayAccentSpec() -> Bool {
    true
}
func shouldFollowGestureOverlayThemeSpec() -> Bool {
    true
}
func shouldMirrorGestureOverlayInRtlSpec() -> Bool {
    true
}
func shouldInsetGestureOverlaySpec() -> Bool {
    true
}
func shouldUseGestureOverlayStateTransitionSpec() -> Bool {
    true
}
func shouldShowGestureOverlayVerticalTrackSpec() -> Bool {
    true
}
func shouldVerifyGestureOverlayLifecycleSpec() -> Bool {
    true
}
func shouldCancelGestureOverlayTimerOnDisposeSpec() -> Bool {
    true
}
func shouldUseGestureOverlayAnimatableSpec() -> Bool {
    true
}
func shouldShowGestureOverlayMaxValueSpec() -> Bool {
    true
}
func shouldAnimateGestureOverlayAlphaSpec() -> Bool {
    true
}
func shouldKeepGestureOverlayAboveVideoSpec() -> Bool {
    true
}
func shouldValidateGestureOverlayProgressSpec() -> Bool {
    true
}
func shouldShowGestureOverlayIconSpec() -> Bool {
    true
}
func shouldUseGestureOverlayReadableStyleSpec() -> Bool {
    true
}
func shouldEmitGestureOverlayVisibilitySpec() -> Bool {
    true
}
func shouldTrackGestureOverlayAxisSpec() -> Bool {
    true
}
func shouldShowGestureOverlayScaleSpec() -> Bool {
    true
}
func shouldKeepGestureOverlayInWindowBoundsSpec() -> Bool {
    true
}
func shouldShowGestureOverlayShadowSpec() -> Bool {
    true
}
func shouldUseGestureOverlayBottomBarsSpec() -> Bool {
    false
}
func shouldAnimateGestureOverlayDirectionSpec() -> Bool {
    true
}
func shouldShowGestureOverlayCountSpec() -> Bool {
    false
}
func shouldUseGestureOverlayTextStyleSpec() -> Bool {
    true
}
func shouldHideGestureOverlayOnStopSpec() -> Bool {
    true
}
func shouldRespectGestureOverlayCutoutsSpec() -> Bool {
    true
}
func shouldTrackGestureOverlayLastEventSpec() -> Bool {
    true
}
func shouldKeepGestureOverlayStateInRememberSpec() -> Bool {
    true
}
func shouldShowGestureOverlayHudSpec() -> Bool {
    true
}
func shouldClearGestureOverlayValueOnCancelSpec() -> Bool {
    true
}
func shouldUseGestureOverlayCompactSizeSpec() -> Bool {
    true
}
func shouldVerifyGestureOverlayInsetsSpec() -> Bool {
    true
}
func shouldPreserveGestureOverlayDurationSpec() -> Bool {
    true
}
func shouldShowGestureOverlayDebugSpec() -> Bool {
    false
}
func shouldEmitGestureOverlayDismissAfterSpec() -> Bool {
    true
}
func shouldUseGestureOverlayColorResourceSpec() -> Bool {
    true
}
func shouldShowGestureOverlayAnimatedSpec() -> Bool {
    true
}
func shouldEnableGestureOverlaySemanticsSpec() -> Bool {
    true
}
func shouldClampGestureOverlayRadiusSpec() -> Bool {
    true
}
func shouldHideGestureOverlayWhenExitingSpec() -> Bool {
    true
}
func shouldDrawGestureOverlayArcSpec() -> Bool {
    true
}
func shouldCleanGestureOverlayOnDetachSpec() -> Bool {
    true
}