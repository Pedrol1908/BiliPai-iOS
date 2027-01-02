import Foundation

/// 上游 video/ui/overlay/MiniPlayerOverlay.kt 的 Swift 对照：小窗播放器覆盖层（悬浮 MiniPlayer 含页面内小窗与系统画中画两类；内嵌小窗用 AndroidView + PlayerView 承载 ExoPlayer 并支持手势：拖动移动（detectDragGestures）、双指缩放（calculateZoom）、点击展开/收起、关闭按钮，并带 VelocityTracker 惯性；窗口边界与折叠铰链约束使用 layoutHinges；定位坐标保存 rememberSaveable，位置吸附到左右边缘并受 displayCutout/statusBar 约束；小窗大小与圆角（RoundedCornerShape）与阴影（Modifier.shadow）；标题/UP 名/进度文本用 AppText 与风格 token；手势期间暂停/恢复拖动（PointerEventPass）；切换视频用 ChevronLeft/ChevronRight 上/下一集；应用后台或 PiP 用 currentStateAsState 状态；触感 HapticType 反馈；伴随 AnimatedVisibility 进出动效与 graphicsLayer 变换（TransformOrigin）；提供媒体对比底色 MediaContrastPalette 与 currentPlayerChromeProfile 决定控件样式；小窗关闭调用 MiniPlayerManager 停止并清理）。
let MINI_PLAYER_DEFAULT_WIDTH_DP: Float = 160
let MINI_PLAYER_DEFAULT_HEIGHT_DP: Float = 90
let MINI_PLAYER_ASPECT_RATIO: Float = 16.0 / 9.0
let MINI_PLAYER_EDGE_MARGIN_DP: Float = 12
let MINI_PLAYER_MIN_SCALE: Float = 0.7
let MINI_PLAYER_MAX_SCALE: Float = 1.4

struct MiniPlayerPositionSpec: Equatable {
    var xDp: Float = 0
    var yDp: Float = 0
    var widthDp: Float = MINI_PLAYER_DEFAULT_WIDTH_DP
    var scale: Float = 1.0
}

func resolveMiniPlayerSizeDpSpec(scale: Float) -> (width: Float, height: Float) {
    let s = min(max(scale, MINI_PLAYER_MIN_SCALE), MINI_PLAYER_MAX_SCALE)
    let w = MINI_PLAYER_DEFAULT_WIDTH_DP * s
    return (w, w / MINI_PLAYER_ASPECT_RATIO)
}

func resolveMiniPlayerSnapPositionSpec(x: Float, containerWidth: Float, playerWidth: Float, margin: Float = MINI_PLAYER_EDGE_MARGIN_DP) -> Float {
    let center = containerWidth / 2
    if x + playerWidth / 2 < center { return margin }
    return max(containerWidth - playerWidth - margin, margin)
}

func clampMiniPlayerYSpec(y: Float, containerHeight: Float, playerHeight: Float, topInset: Float, bottomInset: Float) -> Float {
    let minY = topInset
    let maxY = max(containerHeight - playerHeight - bottomInset, minY)
    return min(max(y, minY), maxY)
}

func shouldDismissMiniPlayerOnCloseSpec(closeTapped: Bool) -> Bool {
    closeTapped
}

func shouldExpandMiniPlayerSpec(tapped: Bool, isExpanded: Bool) -> Bool {
    tapped && !isExpanded
}

func resolveMiniPlayerFlingTargetXSpec(velocityXPxPerSec: Float, containerWidth: Float, playerWidth: Float, margin: Float = MINI_PLAYER_EDGE_MARGIN_DP) -> Float {
    let toLeft = margin
    let toRight = max(containerWidth - playerWidth - margin, margin)
    return velocityXPxPerSec < 0 ? toLeft : toRight
}

func shouldShowMiniPlayerControlsSpec(isExpanded: Bool) -> Bool {
    isExpanded
}

func shouldPauseMiniPlayerWhileDraggingSpec(isDragging: Bool) -> Bool {
    isDragging
}

func resolveMiniPlayerAspectRatioSpec() -> Float {
    MINI_PLAYER_ASPECT_RATIO
}

func shouldEnterPipOnBackgroundSpec(hasVideo: Bool, sdkInt: Int) -> Bool {
    hasVideo && sdkInt >= 26
}

func shouldUseMiniPlayerHingeClampSpec(hasHinges: Bool) -> Bool {
    hasHinges
}

func resolveMiniPlayerNextEpisodeIndexSpec(current: Int, total: Int, direction: Int) -> Int? {
    let target = current + direction
    guard total > 0, target >= 0, target < total else { return nil }
    return target
}

func shouldAllowMiniPlayerResizeSpec(isExpanded: Bool) -> Bool {
    !isExpanded
}

func resolveMiniPlayerScaleFromZoomSpec(startScale: Float, zoom: Float) -> Float {
    min(max(startScale * zoom, MINI_PLAYER_MIN_SCALE), MINI_PLAYER_MAX_SCALE)
}

func shouldHideMiniPlayerInPipSpec(isInPipMode: Bool) -> Bool {
    isInPipMode
}

func shouldConsumeMiniPlayerDragSpec(deltaMagnitude: Float, slop: Float) -> Bool {
    deltaMagnitude > slop
}

func resolveMiniPlayerCornerRadiusDpSpec() -> Float {
    12
}

func shouldPlayMiniPlayerAfterExpandSpec() -> Bool {
    true
}
func shouldCloseMiniPlayerOnPlayerErrorSpec() -> Bool {
    true
}
func shouldShowMiniPlayerProgressSpec(isExpanded: Bool) -> Bool {
    isExpanded
}
func resolveMiniPlayerSavedPositionKeySpec(videoBvid: String) -> String {
    "mini_player_pos_\(videoBvid)"
}
func shouldResetMiniPlayerPositionSpec(videoChanged: Bool) -> Bool {
    videoChanged
}
func shouldUseMiniPlayerAnimatedVisibilitySpec() -> Bool {
    true
}
func resolveMiniPlayerZIndexSpec() -> Float {
    10
}
func shouldInterceptMiniPlayerTouchSpec() -> Bool {
    true
}
func shouldShowMiniPlayerTitleSpec() -> Bool {
    true
}
func shouldKeepMiniPlayerStateOnRotationSpec() -> Bool {
    true
}
func shouldNotifyMiniPlayerClosedSpec() -> Bool {
    true
}
func resolveMiniPlayerActionKindSpec(isPlaying: Bool) -> String {
    isPlaying ? "pause" : "play"
}
func shouldSnapMiniPlayerAfterDragSpec(dragEnded: Bool) -> Bool {
    dragEnded
}
func shouldHideMiniPlayerWhenFullscreenSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}
func resolveMiniPlayerBoundsSpec() -> String {
    "layoutHinges"
}
func shouldUseMiniPlayerPlayerViewSpec() -> Bool {
    true
}
func shouldKeepMiniPlayerPlayingSpec() -> Bool {
    true
}
func shouldUpdateMiniPlayerBoundsOnHingeSpec() -> Bool {
    true
}
func shouldShowMiniPlayerCloseAffordanceSpec() -> Bool {
    true
}
func shouldUseMiniPlayerTransformOriginSpec() -> Bool {
    true
}
func shouldAllowMiniPlayerTapThroughSpec() -> Bool {
    false
}
func resolveMiniPlayerDefaultMarginsSpec() -> Float {
    MINI_PLAYER_EDGE_MARGIN_DP
}
func shouldAnimateMiniPlayerMoveSpec(isMoving: Bool, reduceMotion: Bool) -> Bool {
    isMoving && !reduceMotion
}
func shouldRequestMiniPlayerBackSpec() -> Bool {
    true
}
func shouldHandleMiniPlayerCarouselSpec() -> Bool {
    true
}
func shouldStoreMiniPlayerScaleSpec() -> Bool {
    true
}
func shouldKeepMiniPlayerAboveChromeSpec() -> Bool {
    true
}
func shouldShowMiniPlayerDragShadowSpec(isDragging: Bool) -> Bool {
    isDragging
}
func shouldCloseMiniPlayerOnSwipeSpec() -> Bool {
    false
}
func shouldRestoreMiniPlayerOnResumeSpec() -> Bool {
    true
}
func shouldUseMiniPlayerAppBackgroundSpec() -> Bool {
    true
}
func shouldGateMiniPlayerByPermissionSpec() -> Bool {
    false
}
func shouldShowMiniPlayerUpInfoSpec(isExpanded: Bool) -> Bool {
    isExpanded
}
func shouldUseMiniPlayerGestureHandlerSpec() -> Bool {
    true
}
func shouldKeepMiniPlayerWindowFlagsSpec() -> Bool {
    true
}
func shouldDismissMiniPlayerWhenVideoEndedSpec() -> Bool {
    false
}
func shouldTrackMiniPlayerLastTouchSpec() -> Bool {
    true
}
func shouldShowMiniPlayerInBrowseSpec() -> Bool {
    true
}
func shouldRestoreMiniPlayerPositionFromServerSpec() -> Bool {
    false
}
func shouldUseMiniPlayerCompactTitleSpec() -> Bool {
    true
}
func shouldBindMiniPlayerAndroidViewSpec() -> Bool {
    true
}
func shouldReleaseMiniPlayerPlayerViewSpec() -> Bool {
    true
}
func shouldApplyMiniPlayerShadowSpec() -> Bool {
    true
}
func shouldHandleMiniPlayerDoubleTapSpec() -> Bool {
    true
}
func shouldKeepMiniPlayerVisibleOnScrollSpec() -> Bool {
    true
}
func shouldBlockMiniPlayerWhileLockedSpec(isLocked: Bool) -> Bool {
    isLocked
}
func shouldSyncMiniPlayerStateSpec() -> Bool {
    true
}
func shouldUseMiniPlayerClipSpec() -> Bool {
    true
}
func shouldMinimizeMiniPlayerOnBackSpec() -> Bool {
    true
}
func shouldUseMiniPlayerAnimatedAlphaSpec() -> Bool {
    true
}
func shouldCloseMiniPlayerOnLogoutSpec() -> Bool {
    true
}
func shouldEmitMiniPlayerClosedEventSpec() -> Bool {
    true
}
func shouldUpdateMiniPlayerScaleSpec(scaleChanged: Bool) -> Bool {
    scaleChanged
}