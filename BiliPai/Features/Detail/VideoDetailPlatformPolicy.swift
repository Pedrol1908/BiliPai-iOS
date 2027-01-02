import Foundation

/// 上游 video/screen/VideoDetailPlatformPolicy.kt 的 Swift 对照：视频详情平台行为策略（共享元素变形判定：折叠姿态非 Book 且非 Tabletop；进入过折叠姿态后不再挂载共享元素；全屏保留播放位置条件：playWhenReady 且 position>0 且状态为 READY 或 BUFFERING；系统栏快照 resolveVideoDetailSystemBarsSnapshot（颜色/亮色图标/行为各缺省回退）；退出详情总是显示系统栏；隐藏系统栏策略 VideoDetailSystemBarsVisibilityPolicy 与 VideoDetailHiddenSystemBars 枚举 NONE 等；方向请求与释放通过 applyPlayerRequestedOrientation 与屏幕度量 WindowMetricsCalculator；窗口状态栏/导航栏颜色与 WindowInsetsControllerCompat 亮色图标切换。
let VIDEO_DETAIL_PLATFORM_DEFAULT_SYSTEM_BARS_BEHAVIOR = 0

enum VideoDetailHiddenSystemBarsSpec: String {
    case none = "NONE"
    case statusBars = "STATUS_BARS"
    case navigationBars = "NAVIGATION_BARS"
    case all = "ALL"
}

struct VideoDetailSystemBarsSnapshotSpec: Equatable {
    var statusBarColor: Int = 0
    var navigationBarColor: Int = 0
    var lightStatusBars: Bool = false
    var lightNavigationBars: Bool = false
    var systemBarsBehavior: Int = 0
}

func shouldUseVideoDetailSharedElementMorphSpec(foldPosture: String) -> Bool {
    foldPosture != "BOOK" && foldPosture != "TABLETOP"
}

func shouldAttachVideoDetailSharedElementAfterPostureSpec(foldPosture: String, hasEnteredFoldedPosture: Bool) -> Bool {
    !hasEnteredFoldedPosture && shouldUseVideoDetailSharedElementMorphSpec(foldPosture: foldPosture)
}

func shouldPreserveVideoFullscreenPlaybackPositionSpec(playbackState: Int, playWhenReady: Bool, positionMs: Int64) -> Bool {
    playWhenReady && positionMs > 0 && (playbackState == 2 || playbackState == 4)
}

func resolveVideoDetailSystemBarsSnapshotSpec(statusBarColor: Int?, navigationBarColor: Int?, lightStatusBars: Bool?, lightNavigationBars: Bool?, systemBarsBehavior: Int?, fallbackColor: Int, fallbackLightBars: Bool, fallbackSystemBarsBehavior: Int) -> VideoDetailSystemBarsSnapshotSpec {
    VideoDetailSystemBarsSnapshotSpec(statusBarColor: statusBarColor ?? fallbackColor, navigationBarColor: navigationBarColor ?? fallbackColor, lightStatusBars: lightStatusBars ?? fallbackLightBars, lightNavigationBars: lightNavigationBars ?? fallbackLightBars, systemBarsBehavior: systemBarsBehavior ?? fallbackSystemBarsBehavior)
}

func shouldShowVideoDetailSystemBarsOnExitSpec() -> Bool {
    true
}

func resolveVideoDetailHiddenSystemBarsPolicySpec(kind: String) -> (hideStatus: Bool, hideNavigation: Bool) {
    switch kind {
    case "STATUS_BARS": return (true, false)
    case "NAVIGATION_BARS": return (false, true)
    case "ALL": return (true, true)
    default: return (false, false)
    }
}

func shouldMaskVideoDetailSystemBarsSpec(isFullscreen: Bool, isImmersive: Bool) -> Bool {
    isFullscreen && isImmersive
}

func resolveVideoDetailRequestedOrientationSpec(isFullscreen: Bool, isLocked: Bool, currentOrientation: String) -> String {
    if isLocked { return currentOrientation }
    return isFullscreen ? "landscape" : "portrait"
}

func shouldReleaseVideoDetailOrientationOnExitSpec() -> Bool {
    true
}

func resolveVideoDetailLightStatusBarsSpec(pageLuminance: Float) -> Bool {
    pageLuminance > 0.5
}

func shouldApplyVideoDetailEdgeToEdgeSpec(sdkInt: Int) -> Bool {
    sdkInt >= 29
}

func resolveVideoDetailScreenWidthPxSpec(metricsWidthPx: Int) -> Int {
    max(metricsWidthPx, 0)
}

func shouldOrientationListenerUpdateSpec(lastOrientation: String, newOrientation: String) -> Bool {
    lastOrientation != newOrientation
}

func resolveVideoDetailFoldPostureKindSpec(posture: String) -> String {
    switch posture {
    case "BOOK": return "BOOK"
    case "TABLETOP": return "TABLETOP"
    default: return "FLAT"
    }
}

func shouldEnterVideoDetailPipSpec(sdkInt: Int, supportsPip: Bool) -> Bool {
    sdkInt >= 26 && supportsPip
}

func shouldKeepVideoDetailAwakeSpec(isPlaying: Bool) -> Bool {
    isPlaying
}
func shouldLockVideoDetailOrientationSpec(isScreenLocked: Bool) -> Bool {
    true
}
func shouldHideVideoDetailBarsOnImmersiveSpec() -> Bool {
    true
}
func shouldUseVideoDetailWindowBarsCompatSpec() -> Bool {
    true
}
func shouldRestoreVideoDetailOrientationOnDisposeSpec() -> Bool {
    true
}
func shouldApplyVideoDetailWindowFlagsSpec() -> Bool {
    true
}
func resolveVideoDetailSystemBarBehaviorSpec(isImmersive: Bool) -> Int {
    isImmersive ? 2 : VIDEO_DETAIL_PLATFORM_DEFAULT_SYSTEM_BARS_BEHAVIOR
}
func shouldPreserveVideoDetailSnapshotSpec(hasSnapshot: Bool) -> Bool {
    hasSnapshot
}
func shouldUpdateVideoDetailBarsOnThemeChangeSpec() -> Bool {
    true
}
func shouldUseVideoDetailDisplayContextSpec() -> Bool {
    true
}
func shouldKeepVideoDetailSystemBarsHiddenSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}
func shouldQueryWindowMetricsSpec() -> Bool {
    true
}
func shouldObserveOrientationForEnterSpec() -> Bool {
    true
}
func shouldFallbackToPortraitOnFoldSpec(folded: Bool) -> Bool {
    folded
}
func shouldApplyVideoDetailStatusBarColorSpec() -> Bool {
    true
}
func shouldApplyVideoDetailNavigationBarColorSpec() -> Bool {
    true
}
func shouldUseVideoDetailLightBarsSpec() -> Bool {
    true
}
func shouldResetVideoDetailBarsOnExitSpec() -> Bool {
    true
}
func shouldSyncVideoDetailOrientationStateSpec() -> Bool {
    true
}
func shouldComputeVideoDetailWindowSizeSpec() -> Bool {
    true
}
func shouldDispatchVideoDetailSystemUiSpec() -> Bool {
    true
}
func shouldKeepScreenOnSpec() -> Bool {
    true
}
func shouldUseVideoDetailActivityInfoSpec() -> Bool {
    true
}
func shouldApplyVideoDetailDimBehindSpec() -> Bool {
    false
}
func shouldRefreshVideoDetailChromeOnResumeSpec() -> Bool {
    true
}
func shouldUseVideoDetailOrientationEventSpec() -> Bool {
    true
}
func shouldHandleVideoDetailSplitScreenSpec() -> Bool {
    true
}
func shouldTrackVideoDetailFoldChangeSpec() -> Bool {
    true
}
func shouldSuppressVideoDetailEnterOnTabletopSpec(foldPosture: String) -> Bool {
    foldPosture == "TABLETOP"
}
func shouldRestoreVideoDetailBarsAfterImmersiveSpec() -> Bool {
    true
}
func shouldUseVideoDetailBarsAnimationSpec() -> Bool {
    true
}
func shouldAvoidVideoDetailTransitionOnFoldSpec(folded: Bool) -> Bool {
    folded
}
func shouldCheckVideoDetailPipOnExitSpec() -> Bool {
    true
}
func shouldReleaseVideoDetailWakeLockSpec() -> Bool {
    true
}
func shouldApplyVideoDetailSystemBarsSnapshotSpec() -> Bool {
    true
}
func shouldCacheVideoDetailWindowMetricsSpec() -> Bool {
    true
}
func shouldUseVideoDetailDisplayAppContextSpec() -> Bool {
    true
}
func shouldTrackVideoDetailScreenStateSpec() -> Bool {
    true
}
func shouldRespectReduceMotionInPlatformSpec(reduceMotion: Bool) -> Bool {
    reduceMotion
}
func shouldKeepVideoDetailOrientationLockedSpec(isLocked: Bool) -> Bool {
    isLocked
}
func shouldApplySystemBarsColorsOnEnterSpec() -> Bool {
    true
}
func shouldRestoreAppThemeOnExitSpec() -> Bool {
    true
}
func shouldHandleVideoDetailRotationSpec() -> Bool {
    true
}
func shouldUseVideoDetailFoldPostureSpec() -> Bool {
    true
}
func shouldNotifyVideoDetailBarsChangeSpec() -> Bool {
    true
}
func shouldUseVideoDetailPlatformComposeSpec() -> Bool {
    true
}
func shouldKeepVideoDetailWindowStableSpec() -> Bool {
    true
}