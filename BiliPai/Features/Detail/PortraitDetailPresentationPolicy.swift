import Foundation

/// 上游 video/screen/PortraitDetailPresentationPolicy.kt 的 Swift 对照：竖屏内联详情/独立分页/全屏展示条件、动画规格、评论与折叠播放器交互门控。
struct PortraitInlinePlayerLayoutSpec: Equatable {
    var widthDp: Float
    var heightDp: Float
}

struct StandalonePortraitPagerMotionSpec: Equatable {
    var enterDurationMillis: Int
    var exitDurationMillis: Int
    var exitScaleTarget: Float
    var exitTranslateUpFraction: Float
    var inlineReturnDurationMillis: Int
    var inlineReturnInitialScale: Float
}

enum PortraitFullscreenButtonAction: String, Equatable {
    case enterPortraitFullscreen = "ENTER_PORTRAIT_FULLSCREEN"
}

func portraitCollapseAllows(mode: PortraitPlayerCollapseMode, isVerticalVideo: Bool, isPlaybackPaused: Bool) -> Bool {
    let rule = isVerticalVideo ? mode.portrait : mode.landscape
    switch rule {
    case .collapsed: return true
    case .expanded: return false
    case .paused: return isPlaybackPaused
    }
}

/// 「竖屏直达」走 card→全屏 morph，不能先落官方内联详情再二次跳进 pager。
func shouldUseOfficialInlinePortraitDetailExperience(useTabletLayout: Bool, isVerticalVideo: Bool, portraitExperienceEnabled: Bool, directPortraitEntry: Bool = false) -> Bool {
    if directPortraitEntry { return false }
    return portraitExperienceEnabled && !useTabletLayout && isVerticalVideo
}

func shouldUseSharedPlayerForPortraitFullscreen() -> Bool { true }

func shouldShowStandalonePortraitPager(portraitExperienceEnabled: Bool, isPortraitFullscreen: Bool, useOfficialInlinePortraitDetailExperience: Bool, hasPlayableState: Bool) -> Bool {
    portraitExperienceEnabled && isPortraitFullscreen && hasPlayableState
}

func shouldActivatePortraitFullscreenState(portraitExperienceEnabled: Bool) -> Bool {
    portraitExperienceEnabled
}

func resolveStandalonePortraitPagerMotionSpec() -> StandalonePortraitPagerMotionSpec {
    StandalonePortraitPagerMotionSpec(enterDurationMillis: 240, exitDurationMillis: 220, exitScaleTarget: 0.96, exitTranslateUpFraction: 0.08, inlineReturnDurationMillis: 240, inlineReturnInitialScale: 0.985)
}

func shouldHidePausedInlinePlayerForComments(collapseMode: PortraitPlayerCollapseMode, selectedTabIndex: Int, isPlaybackPaused: Bool, isCommentThreadVisible: Bool = false, isVerticalVideo: Bool = true) -> Bool {
    isPlaybackPaused && portraitCollapseAllows(mode: collapseMode, isVerticalVideo: isVerticalVideo, isPlaybackPaused: isPlaybackPaused) && (selectedTabIndex == 0 || selectedTabIndex == 1 || isCommentThreadVisible)
}

/// Restore the whole player before giving a downward comment drag to refresh.
func shouldEnableCommentPullToRefresh(playerCollapseProgress: Float) -> Bool {
    playerCollapseProgress <= 0
}

/// 收向播放栏时随手势渐显。16:9 紧凑预览仍使用播放器控件。
func shouldShowCollapsedPlayerPlayToolbar(collapseProgress: Float, collapsedViewportHeightDp: Float, isFullscreen: Bool) -> Bool {
    !isFullscreen && collapseProgress > 0 && collapsedViewportHeightDp >= 0 && collapsedViewportHeightDp <= 56.5
}

/// 渐显中的工具栏不抢暂停画面的点击与无障碍焦点。
func canInteractWithCollapsedPlayerPlayToolbar(collapseProgress: Float) -> Bool {
    collapseProgress >= 0.98
}

func shouldEnableInlinePortraitScrollTransform(collapseMode: PortraitPlayerCollapseMode, selectedTabIndex: Int, isVerticalVideo: Bool = true, isPlaybackPaused: Bool = false, isCommentThreadVisible: Bool = false) -> Bool {
    portraitCollapseAllows(mode: collapseMode, isVerticalVideo: isVerticalVideo, isPlaybackPaused: isPlaybackPaused)
}

/// 不交叉淡化播放面；内嵌进入时由视口边界展开承接，直接入场继续由路由负责。
func shouldAnimateStandalonePortraitPager(useSharedPlayer: Bool, directPortraitEntry: Bool = false) -> Bool { false }

func shouldSuppressPhoneDetailBodyForDirectPortraitEntry(directPortraitEntry: Bool, isPortraitFullscreen: Bool) -> Bool {
    directPortraitEntry && isPortraitFullscreen
}

func shouldSuppressPhoneDetailBodyUnderStandalonePortraitPager(portraitExperienceEnabled: Bool, isPortraitFullscreen: Bool, hasPlayableState: Bool) -> Bool {
    portraitExperienceEnabled && isPortraitFullscreen && hasPlayableState
}

func resolvePortraitFullscreenButtonAction(useOfficialInlinePortraitDetailExperience: Bool) -> PortraitFullscreenButtonAction {
    .enterPortraitFullscreen
}

/// 切换 Tab 从不主动请求紧凑播放器；折叠只属于滚动手势及其方向/暂停设置。
func shouldUseCompactInlinePortraitPlayerForCommentTab(useOfficialInlinePortraitDetailExperience: Bool, selectedTabIndex: Int, isPortraitFullscreen: Bool, isCommentThreadVisible: Bool = false, collapseMode: PortraitPlayerCollapseMode = PortraitPlayerCollapseMode(), isVerticalVideo: Bool = true, isPlaybackPaused: Bool = false) -> Bool { false }

func isVideoDetailIntroScrollPastCollapseThreshold(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, thresholdPx: Int = 56) -> Bool {
    firstVisibleItemIndex > 0 || firstVisibleItemScrollOffset > thresholdPx
}

func shouldUseCompactInlinePortraitPlayerForIntroScroll(useOfficialInlinePortraitDetailExperience: Bool, selectedTabIndex: Int, isPortraitFullscreen: Bool, firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, collapseMode: PortraitPlayerCollapseMode = PortraitPlayerCollapseMode(), isVerticalVideo: Bool = true, isPlaybackPaused: Bool = false, introScrollThresholdPx: Int = 56) -> Bool {
    if !useOfficialInlinePortraitDetailExperience || isPortraitFullscreen { return false }
    if !portraitCollapseAllows(mode: collapseMode, isVerticalVideo: isVerticalVideo, isPlaybackPaused: isPlaybackPaused) { return false }
    if selectedTabIndex != 0 { return false }
    return isVideoDetailIntroScrollPastCollapseThreshold(firstVisibleItemIndex: firstVisibleItemIndex, firstVisibleItemScrollOffset: firstVisibleItemScrollOffset, thresholdPx: introScrollThresholdPx)
}