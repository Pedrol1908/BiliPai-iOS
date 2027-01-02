import Foundation

/// 上游 home/components/SideBar.kt 的 Swift 对照：平板端侧边导航栏（条目点击先发 LIGHT 触感再执行 onClick；使用 AppPlatformNavigationRail/AppPlatformNavigationRailItem 渲染；是否展开由 shouldUseExpandedNavigationRailForLayout 依据窗口尺寸类与折叠屏姿态判定；导航能力由 rememberAppNavigationCapabilities 提供；折叠态条目带图标与文本，展开态显示标签；选中态颜色过渡用 animateColorAsState，指示位置用 animateDpAsState 与 AppMotionTokens；内容受全局壁纸保护色 resolveGlobalWallpaperProtectiveColor 与 LocalGlobalWallpaperBackdropVisible 影响，模糊通过 unifiedBlur 与 HazeState；安全区按 WindowInsets.safeDrawing 左右注入；支持 side bar 开关与布局切换图标（ViewSidebar / SwapHoriz）；点击时间防抖（SystemClock 记录上次点击毫秒）；焦点组 focusGroup 保证键盘导航。
let SIDE_BAR_ITEM_TAP_HAPTIC = "LIGHT"
let SIDE_BAR_TAP_DEBOUNCE_MS: Int64 = 300
let SIDE_BAR_RAIL_WIDTH_COMPACT_DP: Float = 72
let SIDE_BAR_RAIL_WIDTH_EXPANDED_DP: Float = 200

func shouldUseExpandedSideBarSpec(windowSizeClassExpanded: Bool, isTabletopPosture: Bool) -> Bool {
    windowSizeClassExpanded && !isTabletopPosture
}

func resolveSideBarWidthDpSpec(expanded: Bool) -> Float {
    expanded ? SIDE_BAR_RAIL_WIDTH_EXPANDED_DP : SIDE_BAR_RAIL_WIDTH_COMPACT_DP
}

func shouldAcceptSideBarTapSpec(lastTapAtMs: Int64, nowMs: Int64, debounceMs: Int64 = SIDE_BAR_TAP_DEBOUNCE_MS) -> Bool {
    lastTapAtMs == 0 || nowMs - lastTapAtMs >= debounceMs
}

func shouldApplySideBarHazeSpec(isBlurEnabled: Bool, hasHazeState: Bool) -> Bool {
    isBlurEnabled && hasHazeState
}

func shouldUseSideBarWallpaperProtectiveColorSpec(globalWallpaperVisible: Bool) -> Bool {
    globalWallpaperVisible
}

func shouldShowSideBarLabelsSpec(expanded: Bool) -> Bool {
    expanded
}

func resolveSideBarItemSelectedColorKeySpec(selected: Bool) -> String {
    selected ? "primaryContainer" : "transparent"
}

func shouldEnableSideBarFocusGroupSpec() -> Bool {
    true
}

func resolveSideBarSafeAreaSidesSpec() -> [String] {
    ["left", "right"]
}

func shouldShowSideBarLayoutToggleSpec(hasToggleHandler: Bool) -> Bool {
    hasToggleHandler
}

func resolveSideBarIndicatorOffsetDpSpec(index: Int, itemHeightDp: Float) -> Float {
    Float(max(index, 0)) * itemHeightDp
}

func shouldAnimateSideBarIndicatorSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}

func resolveSideBarItemIconSizeDpSpec() -> Float {
    24
}

func shouldUseSideBarSwapHorizToggleSpec(isRailMode: Bool) -> Bool {
    isRailMode
}

func resolveSideBarNavigationCapabilitiesSourceSpec() -> String {
    "rememberAppNavigationCapabilities"
}

func shouldKeepSideBarScrollPositionSpec() -> Bool {
    true
}

func resolveSideBarPaddingHorizontalDpSpec() -> Float {
    8
}

func shouldShowSideBarDividerSpec(itemCount: Int) -> Bool {
    itemCount > 1
}

func resolveSideBarDefaultCollapsedSpec() -> Bool {
    true
}

func shouldLockSideBarOrientationSpec() -> Bool {
    false
}

func shouldShowSideBarFooterSpec() -> Bool {
    true
}

func resolveSideBarItemLabelMaxLinesSpec() -> Int {
    1
}

func shouldUseSideBarAnimatedColorSpec() -> Bool {
    true
}

func shouldRequestSideBarFocusSpec() -> Bool {
    false
}

func shouldResetSideBarSelectionSpec() -> Bool {
    false
}

func shouldUseSideBarDynamicItemSpec() -> Bool {
    true
}

func shouldDeferSideBarClickAfterAnimSpec() -> Bool {
    false
}

func shouldShowSideBarBadgeSpec(hasBadge: Bool) -> Bool {
    hasBadge
}

func resolveSideBarVerticalPaddingDpSpec() -> Float {
    8
}