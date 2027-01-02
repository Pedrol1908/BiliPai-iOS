import Foundation

/// 上游 video/screen/VideoDetailOverlayHost.kt 的 Swift 对照：视频详情覆盖层宿主（接收视口/播放状态与全部覆盖层动作；底部评论/简介面板用 PagerState 与 TabRow 指示器、LazyColumn 列表；悬浮/固定顶栏随滚动折叠用 NestedScrollConnection 与 animateFloatAsState 计算折叠进度；覆盖层按钮含填充色解析 resolveFilledButtonContainerColor/ContentColor；返回键用 NavigationBackHandler 与 NavigationEventState；全屏与锁定与沉浸态用 AnimatedVisibility 淡入/滑入/缩放退场；使用 AppMotionTokens 与 LocalComponentMotionEnabled 降级动效；顶部状态栏/导航栏颜色与亮度（luminance/toArgb）同步；音量/亮度手势与进度拖动、长按倍速、画中画入口；OrientationEventListener 跟踪屏幕方向；带 listSaver 保存可折叠状态与选中 tab）。
enum VideoDetailOverlayPanelSpec: String {
    case intro = "INTRO"
    case comments = "COMMENTS"
}

let VIDEO_DETAIL_OVERLAY_PANEL_PAGES = 2
let VIDEO_DETAIL_OVERLAY_TOP_CHROME_FADE_RANGE_DP: Float = 96

struct VideoDetailOverlayHostInputsSpec: Equatable {
    var isFullscreen: Bool = false
    var isScreenLocked: Bool = false
    var controlsVisible: Bool = true
    var activePanel: String = "INTRO"
    var isScrubbing: Bool = false
    var orientation: String = "portrait"
}

func resolveVideoDetailOverlayPanelIndexSpec(panel: String) -> Int {
    panel == "COMMENTS" ? 1 : 0
}

func resolveVideoDetailOverlayPanelKeysSpec() -> [String] {
    ["INTRO", "COMMENTS"]
}

func shouldCollapseVideoDetailChromeSpec(scrollOffsetPx: Float, fadeRangePx: Float = VIDEO_DETAIL_OVERLAY_TOP_CHROME_FADE_RANGE_DP) -> Bool {
    guard fadeRangePx > 0 else { return false }
    return scrollOffsetPx / fadeRangePx >= 1
}

func resolveVideoDetailChromeAlphaSpec(scrollOffsetPx: Float, fadeRangePx: Float = VIDEO_DETAIL_OVERLAY_TOP_CHROME_FADE_RANGE_DP) -> Float {
    guard fadeRangePx > 0 else { return 0 }
    return min(max(1 - scrollOffsetPx / fadeRangePx, 0), 1)
}

func shouldShowVideoDetailControlsSpec(isScreenLocked: Bool, controlsVisible: Bool) -> Bool {
    controlsVisible || isScreenLocked
}

func shouldAllowVideoDetailBackSpec(isScreenLocked: Bool) -> Bool {
    !isScreenLocked
}

func resolveVideoDetailEnterTransitionSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeIn" : "fadeIn+slideInVertically"
}

func resolveVideoDetailExitTransitionSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeOut" : "fadeOut+slideOutVertically"
}

func shouldHandleVideoDetailLongPressSpeedSpec(isFullscreen: Bool, isLocked: Bool) -> Bool {
    isFullscreen && !isLocked
}

func shouldShowVideoDetailLockButtonSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}

func shouldUseVideoDetailOrientationListenerSpec() -> Bool {
    true
}

func resolveVideoDetailStatusBarLightSpec(pageLuminance: Float) -> Bool {
    pageLuminance > 0.5
}

func shouldShowVideoDetailPipEntrySpec(sdkInt: Int, supportsPip: Bool) -> Bool {
    sdkInt >= 26 && supportsPip
}

func resolveVideoDetailGestureKindSpec(deltaX: Float, deltaY: Float, slopPx: Float) -> String {
    if abs(deltaX) <= slopPx && abs(deltaY) <= slopPx { return "none" }
    return abs(deltaX) > abs(deltaY) ? "horizontalSeek" : "verticalAdjust"
}

func shouldShowVideoDetailScrubPreviewSpec(isScrubbing: Bool, hasPosition: Bool) -> Bool {
    isScrubbing && hasPosition
}

func resolveVideoDetailSaveablePanelKeySpec(panel: String) -> String {
    "video_detail_panel_\(panel)"
}

func shouldPauseVideoDetailOnBackPressSpec() -> Bool {
    true
}

func shouldShowVideoDetailBrightnessOverlaySpec(adjusting: Bool) -> Bool {
    adjusting
}

func shouldShowVideoDetailVolumeOverlaySpec(adjusting: Bool) -> Bool {
    adjusting
}

func resolveVideoDetailOverlayZIndexSpec(kind: String) -> Float {
    switch kind {
    case "lock": return 3
    case "controls": return 2
    case "panel": return 1
    default: return 0
    }
}

func shouldTriggerVideoDetailHapticOnSeekSpec(kind: String) -> Bool {
    kind == "LIGHT" || kind == "MEDIUM"
}

func shouldUseVideoDetailMotionTokensSpec() -> Bool {
    true
}

func resolveVideoDetailPanelHeightFractionSpec(isTablet: Bool) -> Float {
    isTablet ? 0.55 : 0.7
}

func shouldShowVideoDetailCommentBadgeSpec(count: Int) -> Bool {
    count > 0
}

func shouldResetVideoDetailOverlayOnVideoChangeSpec(videoChanged: Bool) -> Bool {
    videoChanged
}
func shouldDismissVideoDetailPanelOnBackSpec(isFullscreen: Bool) -> Bool {
    !isFullscreen
}
func shouldShowVideoDetailTopBarSpec(isFullscreen: Bool) -> Bool {
    !isFullscreen
}
func shouldKeepVideoDetailControlsWhileScrubbingSpec(isScrubbing: Bool) -> Bool {
    isScrubbing
}
func shouldRequestOrientationLockSpec(isFullscreen: Bool, isScreenLocked: Bool) -> Bool {
    isFullscreen && !isScreenLocked
}
func resolveVideoDetailDoubleTapActionSpec() -> String {
    "togglePlayPause"
}
func shouldHandleVideoDetailDoubleTapSpec(enabled: Bool) -> Bool {
    enabled
}
func shouldShowVideoDetailSpeedBadgeSpec(speed: Float) -> Bool {
    abs(speed - 1) > 0.01
}
func shouldShowVideoDetailQualityLabelSpec(quality: String) -> Bool {
    !quality.isEmpty
}
func shouldUseVideoDetailSafeAreaSpec() -> Bool {
    true
}
func shouldAnimateVideoDetailPanelResizeSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}
func shouldConsumeVideoDetailNestedScrollSpec() -> Bool {
    true
}
func resolveVideoDetailOverlayInputCountSpec() -> Int {
    20
}
func shouldPreventVideoDetailTouchThroughSpec() -> Bool {
    true
}
func shouldShowVideoDetailGestureHintSpec() -> Bool {
    false
}
func shouldDismissVideoDetailLockOnTapSpec() -> Bool {
    false
}
func resolveVideoDetailScrimAlphaSpec(isFullscreen: Bool) -> Float {
    isFullscreen ? 0.35 : 0.5
}
func shouldShowVideoDetailFullscreenButtonSpec() -> Bool {
    true
}
func shouldRequestImmersiveModeSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}
func shouldRestoreSystemBarsOnExitSpec() -> Bool {
    true
}
func resolveVideoDetailSliderWidthSpec() -> Float {
    260
}
func shouldTrackVideoDetailOrientationSpec() -> Bool {
    true
}
func shouldIgnoreVideoDetailHoverSpec() -> Bool {
    true
}
func shouldShowVideoDetailReplaySpec(ended: Bool) -> Bool {
    ended
}
func shouldUseVideoDetailAnimatedVisibilitySpec() -> Bool {
    true
}
func shouldKeepVideoDetailStateInListSaverSpec() -> Bool {
    true
}
func shouldApplyVideoDetailMotionEnabledGateSpec() -> Bool {
    true
}
func shouldUseVideoDetailLuminanceContrastSpec() -> Bool {
    true
}
func shouldShowVideoDetailErrorToastSpec(messageNonEmpty: Bool) -> Bool {
    messageNonEmpty
}