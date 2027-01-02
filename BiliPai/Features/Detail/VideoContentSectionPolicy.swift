import Foundation

/// 上游 video/screen/VideoContentSection.kt 的 Swift 对照：详情简介/评论分段（350ms 双击窗口、弹幕发送/切换显隐、<400dp 两套布局规格、液态 Dock 复用与宽度公式、切换 360/300ms、折叠跟手进度与嵌套滚动消费）。
let VIDEO_CONTENT_TAB_DOUBLE_TAP_WINDOW_MS: Int64 = 350
let PHONE_VIDEO_DETAIL_TAB_BAR_MIN_HEIGHT_DP: Float = 48

struct VideoContentTabBarLayoutSpecSpec: Equatable {
    let tabsRowWeight: Float
    let tabsRowScrollable: Bool
    let containerHorizontalPaddingDp: Int
    let tabHorizontalPaddingDp: Int
    let tabVerticalPaddingDp: Int
    let tabSpacingDp: Int
    let selectedTabFontSizeSp: Int
    let unselectedTabFontSizeSp: Int
    let indicatorWidthDp: Int
    let segmentedControlHeightDp: Int
    let segmentedControlIndicatorHeightDp: Int
}

struct VideoContentTabBarLiquidChromeSpecSpec: Equatable {
    let reusesLiquidGlassDock: Bool
    let segmentedControlHeightDp: Int
    let segmentedControlIndicatorHeightDp: Int
    let labelFontSizeSp: Int
    let itemWidthDp: Int?
    let liquidGlassEffectsEnabled: Bool
    let useTransparentTabRowBackground: Bool
}

struct VideoContentTabBarDanmakuActionLayoutPolicySpec: Equatable {
    let toggleIconSizeDp: Int
    let toggleButtonSizeDp: Int
    let toggleTrailingPaddingDp: Int
    let sendMinHeightDp: Int
    let sendTextSizeSp: Int
    let sendLabel: String
}

struct VideoContentTabSwitchAnimationSpecSpec: Equatable {
    let durationMs: Int
}

struct VideoContentTabBarCollapseScrollUpdateSpec: Equatable {
    let nextCollapsePx: Float
    let consumedY: Float
}

func shouldShowDanmakuSendInputSpec(isPlayerCollapsed: Bool) -> Bool {
    !isPlayerCollapsed
}

func isVideoContentTabDoubleTapSpec(selectedTabIndex: Int, tappedTabIndex: Int, lastTappedTabIndex: Int, lastTapAtMs: Int64, nowMs: Int64, windowMs: Int64 = VIDEO_CONTENT_TAB_DOUBLE_TAP_WINDOW_MS) -> Bool {
    if selectedTabIndex != tappedTabIndex { return false }
    if lastTappedTabIndex != tappedTabIndex || lastTapAtMs <= 0 { return false }
    let delta = nowMs - lastTapAtMs
    return delta >= 0 && delta <= windowMs
}

func shouldShowVideoContentTabBarDanmakuActionsSpec(selectedTabIndex: Int) -> Bool {
    selectedTabIndex == 0 || selectedTabIndex == 1
}

func resolveVideoContentTabBarIndicatorScaleClearanceSpec(pressedHeightDp: Float, containerHeightDp: Float) -> Bool {
    pressedHeightDp > containerHeightDp
}

func resolveVideoContentTabBarDockItemWidthDpSpec(labelFontSizeSp: Int) -> Int {
    if labelFontSizeSp <= 0 { return 0 }
    return labelFontSizeSp * 2 + 40
}

func shouldReuseVideoContentTabBarLiquidGlassDockSpec(androidNativeLiquidGlassEnabled: Bool, hasBackdrop: Bool) -> Bool {
    androidNativeLiquidGlassEnabled && hasBackdrop
}

func resolveVideoContentTabBarStartPaddingDpSpec(reusesLiquidGlassDock: Bool, containerHorizontalPaddingDp: Int) -> Int {
    reusesLiquidGlassDock ? 16 : containerHorizontalPaddingDp
}

func resolveVideoContentTabBarLiquidChromeSpecSpec(androidNativeLiquidGlassEnabled: Bool, hasBackdrop: Bool, layoutSpec: VideoContentTabBarLayoutSpecSpec) -> VideoContentTabBarLiquidChromeSpecSpec {
    let reuses = shouldReuseVideoContentTabBarLiquidGlassDockSpec(androidNativeLiquidGlassEnabled: androidNativeLiquidGlassEnabled, hasBackdrop: hasBackdrop)
    let labelSize = layoutSpec.unselectedTabFontSizeSp
    return VideoContentTabBarLiquidChromeSpecSpec(reusesLiquidGlassDock: reuses, segmentedControlHeightDp: layoutSpec.segmentedControlHeightDp, segmentedControlIndicatorHeightDp: layoutSpec.segmentedControlIndicatorHeightDp, labelFontSizeSp: labelSize, itemWidthDp: reuses ? resolveVideoContentTabBarDockItemWidthDpSpec(labelFontSizeSp: labelSize) : nil, liquidGlassEffectsEnabled: reuses, useTransparentTabRowBackground: reuses)
}

func resolveVideoContentTabBarLayoutSpecSpec(widthDp: Int, segmentedIndicatorHeightDp: Int) -> VideoContentTabBarLayoutSpecSpec {
    if widthDp < 400 {
        return VideoContentTabBarLayoutSpecSpec(tabsRowWeight: 1, tabsRowScrollable: true, containerHorizontalPaddingDp: 8, tabHorizontalPaddingDp: 8, tabVerticalPaddingDp: 7, tabSpacingDp: 10, selectedTabFontSizeSp: 16, unselectedTabFontSizeSp: 15, indicatorWidthDp: 28, segmentedControlHeightDp: 40, segmentedControlIndicatorHeightDp: segmentedIndicatorHeightDp)
    }
    return VideoContentTabBarLayoutSpecSpec(tabsRowWeight: 1, tabsRowScrollable: true, containerHorizontalPaddingDp: 12, tabHorizontalPaddingDp: 12, tabVerticalPaddingDp: 8, tabSpacingDp: 16, selectedTabFontSizeSp: 17, unselectedTabFontSizeSp: 16, indicatorWidthDp: 32, segmentedControlHeightDp: 40, segmentedControlIndicatorHeightDp: segmentedIndicatorHeightDp)
}

func resolveVideoContentTabBarDanmakuActionLayoutPolicySpec(widthDp: Int, minimumTouchTargetDp: Int = 48) -> VideoContentTabBarDanmakuActionLayoutPolicySpec {
    let compact = widthDp < 400
    return VideoContentTabBarDanmakuActionLayoutPolicySpec(toggleIconSizeDp: 22, toggleButtonSizeDp: minimumTouchTargetDp, toggleTrailingPaddingDp: compact ? 4 : 6, sendMinHeightDp: minimumTouchTargetDp, sendTextSizeSp: 12, sendLabel: "发弹幕")
}

func resolveVideoContentTabSwitchAnimationSpecSpec(presentation: String, liquidGlassEnabled: Bool = false) -> VideoContentTabSwitchAnimationSpecSpec {
    if liquidGlassEnabled { return VideoContentTabSwitchAnimationSpecSpec(durationMs: 360) }
    if presentation == "MOVING_CAPSULE" { return VideoContentTabSwitchAnimationSpecSpec(durationMs: 360) }
    return VideoContentTabSwitchAnimationSpecSpec(durationMs: 300)
}

func resolveVideoContentEffectiveSelectedTabIndexSpec(currentPage: Int, targetPage: Int, isScrollInProgress: Bool, pageCount: Int) -> Int {
    if pageCount <= 0 { return 0 }
    let current = (currentPage >= 0 && currentPage < pageCount) ? currentPage : 0
    if isScrollInProgress && targetPage >= 0 && targetPage < pageCount { return targetPage }
    return current
}

func resolveVideoContentCommentChromeHeightFractionSpec(pagePosition: Float) -> Float {
    pagePosition.isFinite ? min(max(pagePosition, 0), 1) : 0
}

func shouldEnableVideoContentHorizontalPagerSwipeSpec(currentPage: Int, commentPageIndex: Int, isPagerScrollInProgress: Bool) -> Bool {
    true
}

func isVideoContentCommentListAtTopSpec(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int) -> Bool {
    firstVisibleItemIndex <= 0 && firstVisibleItemScrollOffset <= 0
}

func shouldKeepVideoContentTabBarCollapseSpec(settingEnabled: Bool, selectedTabIndex: Int, commentPageIndex: Int = 1) -> Bool {
    settingEnabled && selectedTabIndex == commentPageIndex
}

func resolveVideoContentTabBarCollapseProgressSpec(collapsePx: Float, maxCollapsePx: Float, selectedTabIndex: Int, listAtTop: Bool, enabled: Bool = true, commentPageIndex: Int = 1) -> Float {
    if !enabled { return 0 }
    if selectedTabIndex != commentPageIndex { return 0 }
    if maxCollapsePx <= 0 { return 0 }
    if !listAtTop { return 1 }
    return min(max(collapsePx / maxCollapsePx, 0), 1)
}

func reduceVideoContentTabBarCollapseOnPreScrollSpec(collapsePx: Float, maxCollapsePx: Float, availableY: Float, listAtTop: Bool, enabled: Bool) -> VideoContentTabBarCollapseScrollUpdateSpec? {
    if !enabled || maxCollapsePx <= 0 || availableY == 0 { return nil }
    let clamped = min(max(collapsePx, 0), maxCollapsePx)
    if availableY < 0 {
        let room = maxCollapsePx - clamped
        if room <= 0 { return nil }
        let take = min(-availableY, room)
        if take <= 0 { return nil }
        return VideoContentTabBarCollapseScrollUpdateSpec(nextCollapsePx: clamped + take, consumedY: -take)
    }
    if !listAtTop || clamped <= 0 { return nil }
    let take = min(availableY, clamped)
    if take <= 0 { return nil }
    return VideoContentTabBarCollapseScrollUpdateSpec(nextCollapsePx: clamped - take, consumedY: take)
}

func reduceVideoContentTabBarCollapseOnPostScrollSpec(collapsePx: Float, maxCollapsePx: Float, availableY: Float, listAtTop: Bool, enabled: Bool) -> VideoContentTabBarCollapseScrollUpdateSpec? {
    if !enabled || maxCollapsePx <= 0 || availableY <= 0 || !listAtTop { return nil }
    let clamped = min(max(collapsePx, 0), maxCollapsePx)
    if clamped <= 0 { return nil }
    let take = min(availableY, clamped)
    if take <= 0 { return nil }
    return VideoContentTabBarCollapseScrollUpdateSpec(nextCollapsePx: clamped - take, consumedY: take)
}

func resolveVideoContentTabBarCollapsePxWhenListLeavesTopSpec(collapsePx: Float, maxCollapsePx: Float, listAtTop: Bool, enabled: Bool, returningToTop: Bool = false) -> Float {
    if !enabled || maxCollapsePx <= 0 { return 0 }
    if !listAtTop { return maxCollapsePx }
    if returningToTop { return 0 }
    return min(max(collapsePx, 0), maxCollapsePx)
}