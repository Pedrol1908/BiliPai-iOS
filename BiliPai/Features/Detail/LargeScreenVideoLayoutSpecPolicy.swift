import Foundation

/// 上游 video/screen/LargeScreenVideoLayout.kt 的 Swift 对照：大屏（平板/折叠）视频详情布局（承载 TabletDetailScroll 滚动状态、窗口宽高、VideoPlayerState、VideoPlaybackUiState 与评论/子回复/互动状态；播放器区用 VideoPlayerSection 与 VideoPlayerSectionActions/State 以及 PageBackdropOutlet 舞台背板；折叠铰链侧边使用 FoldableHingePaneSide 与 parallax/回退磨砂效果；共享元素转场沿用 videoCoverSharedElementKey、bounds 变换与源圆角 resolveVideoSharedTransitionSourceCornerDp，按 LocalVideoTransitionAdaptiveInfo 与速度设置解析动效；直播源直接共享元素与导航 Surface Texture 由 resolveAllowLivePlayerSharedElementForMorph / resolveNavigationLiveSurfaceTextureEnabled 决定；右侧第二栏默认页签来自 TabletSecondaryDefaultTab 与 SettingsManager；播放器玻璃可见时长用 PLAYER_GLASS_VISIBILITY_DURATION_MS；支持 VideoShareSheetHost 与分享载荷 buildVideoSharePayload；进度数据 PbpProgressData、标记 ViewPoint 与背景音乐 BgmInfo；评论数用 resolveReplyCount(CommentSubjectKey)）。
let LARGE_SCREEN_SECONDARY_MIN_PANE_WIDTH_DP: Float = 360
let LARGE_SCREEN_PLAYER_MIN_WIDTH_DP: Float = 420
let LARGE_SCREEN_PANE_SPACING_DP: Float = 16

struct LargeScreenLayoutInputsSpec: Equatable {
    var windowWidthDp: Float = 0
    var windowHeightDp: Float = 0
    var isTablet: Bool = false
    var hasHinge: Bool = false
    var secondaryTab: String = "INTRO"
    var isFullscreen: Bool = false
    var isPortrait: Bool = false
    var hasVideo: Bool = true
}

func resolveLargeScreenIsTwoPaneSpec(windowWidthDp: Float, minPaneWidthDp: Float = LARGE_SCREEN_SECONDARY_MIN_PANE_WIDTH_DP) -> Bool {
    windowWidthDp >= minPaneWidthDp * 2
}

func resolveLargeScreenPlayerWidthDpSpec(windowWidthDp: Float, secondaryPaneWidthDp: Float, spacingDp: Float = LARGE_SCREEN_PANE_SPACING_DP, twoPane: Bool) -> Float {
    guard twoPane else { return windowWidthDp }
    return max(windowWidthDp - secondaryPaneWidthDp - spacingDp, LARGE_SCREEN_PLAYER_MIN_WIDTH_DP)
}

func resolveLargeScreenPlayerHeightDpSpec(playerWidthDp: Float, aspectRatio: Float = 16.0 / 9.0) -> Float {
    guard aspectRatio > 0 else { return playerWidthDp * 9 / 16 }
    return playerWidthDp / aspectRatio
}

func shouldUseLargeScreenHingeFallbackSpec(hasHinge: Bool) -> Bool {
    hasHinge
}

func shouldRespectLargeScreenTransitionSpeedSpec(hasSpeedSettings: Bool) -> Bool {
    hasSpeedSettings
}

func shouldUseLargeScreenPlayerGlassSpec(liquidGlassEnabled: Bool, isFullscreen: Bool) -> Bool {
    liquidGlassEnabled && !isFullscreen
}

func resolveLargeScreenReplyCountSpec(base: Int, pending: Int) -> Int {
    max(base, 0) + max(pending, 0)
}

func shouldShowLargeScreenSecondaryPaneSpec(twoPane: Bool, secondaryTab: String) -> Bool {
    twoPane && !secondaryTab.isEmpty
}

func resolveLargeScreenDefaultSecondaryTabSpec(settingValue: String) -> String {
    settingValue.isEmpty ? "INTRO" : settingValue
}

func shouldAllowLiveSharedElementForMorphSpec(canShare: Bool, isMorphing: Bool) -> Bool {
    canShare && isMorphing
}

func shouldUseNavigationTextureForLiveSpec(surfaceTextureAvailable: Bool) -> Bool {
    surfaceTextureAvailable
}

func shouldOpenShareSheetFromLargeScreenSpec(shareClicked: Bool, hasVideo: Bool) -> Bool {
    shareClicked && hasVideo
}

func resolveLargeScreenScrollNestedSpec() -> String {
    "nestedScroll"
}

func shouldKeepPlayerPinnedWhileScrollingSpec() -> Bool {
    true
}

func resolveLargeScreenStatusBarPaddingSpec() -> String {
    "statusBarsPadding"
}

func shouldUseLargeScreenGlassVisibilityDurationSpec() -> Bool {
    true
}

func resolveLargeScreenSplitRatioSpec(secondaryWidthDp: Float, totalWidthDp: Float) -> Float {
    guard totalWidthDp > 0 else { return 0 }
    return min(max(secondaryWidthDp / totalWidthDp, 0), 1)
}

func shouldEnableLargeScreenCoWatchSpec(isTablet: Bool, twoPane: Bool) -> Bool {
    isTablet && twoPane
}

func resolveLargeScreenTimelineMarkKeySpec(startMs: Int64, endMs: Int64) -> String {
    "\(startMs):\(endMs)"
}

func shouldUseLargeScreenBackdropOutletSpec(hasBackdrop: Bool) -> Bool {
    hasBackdrop
}

func shouldHideLargeScreenShareWhenFullscreenSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}

func resolveLargeScreenCommentPanelHeightFractionSpec(isTablet: Bool) -> Float {
    isTablet ? 0.5 : 0.7
}

func shouldUseLargeScreenAmbientLayoutSpec(ambientEnabled: Bool, hasVideo: Bool) -> Bool {
    ambientEnabled && hasVideo
}

func shouldCollapseLargeScreenSecondaryOnBackSpec(isFullscreen: Bool, hasSecondary: Bool) -> Bool {
    !isFullscreen && hasSecondary
}

func resolveLargeScreenTransitionCornerRadiusSpec(sourceCornerDp: Float) -> Float {
    max(sourceCornerDp, 0)
}

func shouldKeepLargeScreenPlayerAliveOnTabSwitchSpec() -> Bool {
    true
}

func resolveLargeScreenWindowSizeKeySpec(widthDp: Float, heightDp: Float) -> String {
    "\(Int(widthDp))x\(Int(heightDp))"
}

func shouldUseLargeScreenLandscapeOnlySpec(isPortrait: Bool) -> Bool {
    !isPortrait
}

func shouldShowLargeScreenEngagementRailSpec(isTablet: Bool, isPortrait: Bool) -> Bool {
    isTablet && isPortrait
}
func shouldUseLargeScreenFoldablePaneSpec(hasHinge: Bool, twoPane: Bool) -> Bool {
    hasHinge || twoPane
}
func resolveLargeScreenSecondaryPaneKeySpec(tab: String) -> String {
    "large_screen_pane_\(tab)"
}
func shouldUpdateLargeScreenOnWindowResizeSpec(sizeChanged: Bool) -> Bool {
    sizeChanged
}
func shouldDeferLargeScreenHeavyWorkSpec(isScrolling: Bool) -> Bool {
    isScrolling
}
func shouldRequestLargeScreenFocusSpec() -> Bool {
    false
}
func shouldLogLargeScreenLayoutSpec() -> Bool {
    false
}
func shouldPreserveLargeScreenPlaybackOnResizeSpec() -> Bool {
    true
}
func resolveLargeScreenContentMaxWidthDpSpec() -> Float {
    1440
}
func shouldUseLargeScreenCompactTopBarSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}
func shouldAnimateLargeScreenPaneChangeSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}
func shouldShiftLargeScreenForHingeSpec(hasHinge: Bool, isPortrait: Bool) -> Bool {
    hasHinge && !isPortrait
}
func shouldUseLargeScreenDualBackdropSpec(twoPane: Bool) -> Bool {
    twoPane
}
func shouldDetachLargeScreenShareHostSpec(isFullscreen: Bool) -> Bool {
    false
}
func shouldUseLargeScreenCompactCommentSpec(isTablet: Bool) -> Bool {
    isTablet
}
func shouldKeepLargeScreenCommentDraftSpec() -> Bool {
    true
}
func shouldRefreshLargeScreenOnUserChangeSpec(userChanged: Bool) -> Bool {
    userChanged
}
func shouldUseLargeScreenAdaptiveMotionSpec() -> Bool {
    true
}
func shouldAvoidLargeScreenRecompositionSpec() -> Bool {
    true
}
func shouldHandleLargeScreenRotationSpec() -> Bool {
    true
}
func shouldTrackLargeScreenResizeCountSpec() -> Bool {
    false
}