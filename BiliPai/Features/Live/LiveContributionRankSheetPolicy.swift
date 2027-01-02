import Foundation

/// 上游 live/components/LiveContributionRankSheet.kt 的 Swift 对照：直播贡献榜弹层（初始页按 rankType 在枚举中的下标且不小于 0；每个房间每类榜各有独立页面状态与列表状态；面板高度横屏取满屏高、竖屏取 0.7 屏高；标题 12dp 内边距与 titleLarge；标签选中同页则回顶、否则动画切换；横向 pager 禁用手势而走竖向优先滑动；回顶仅在列表可向上滚动时动画；状态栏回顶在 pager 非滚动中才响应当前 settledPage；玻璃主题下指示器按标签宽度自适应）。
let LIVE_RANK_SHEET_VERTICAL_HEIGHT_FRACTION: Float = 0.7
let LIVE_RANK_SHEET_HORIZONTAL_HEIGHT_FRACTION: Float = 1.0
let LIVE_RANK_SHEET_TITLE_PADDING_DP: Float = 12
let LIVE_RANK_SHEET_TITLE_RESOURCE = "w12_live_high_energy_rank"

func resolveLiveRankSheetPanelHeightDpSpec(screenHeightDp: Float, isLandscape: Bool) -> Float {
    screenHeightDp * (isLandscape ? LIVE_RANK_SHEET_HORIZONTAL_HEIGHT_FRACTION : LIVE_RANK_SHEET_VERTICAL_HEIGHT_FRACTION)
}

func resolveLiveRankInitialPageSpec(rankTypeIndex: Int) -> Int {
    max(rankTypeIndex, 0)
}

func shouldScrollToTopOnTabSelectionSpec(selectedIndex: Int, currentPage: Int) -> Bool {
    selectedIndex == currentPage
}

func canPerformRankScrollToTopSpec(canScrollBackward: Bool) -> Bool {
    canScrollBackward
}

func shouldHandleRankScrollToTopSpec(isPagerScrollInProgress: Bool) -> Bool {
    !isPagerScrollInProgress
}

func resolveLiveRankListStateKeySpec(roomId: Int64, rankTypeKey: String) -> String {
    "\(roomId)|\(rankTypeKey)"
}

func shouldAdaptLiveRankGlassIndicatorSpec(liquidGlassEnabled: Bool) -> Bool {
    !liquidGlassEnabled
}

let LIVE_RANK_TAB_ROLE = "SECONDARY"

func isLiveRankPagerUserScrollEnabledSpec() -> Bool {
    false
}

func resolveLiveRankPageIndexCountSpec(rankTypeCount: Int) -> Int {
    max(rankTypeCount, 0)
}