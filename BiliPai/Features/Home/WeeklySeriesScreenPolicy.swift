import Foundation

/// 上游 home/WeeklySeriesScreen.kt 的 Swift 对照：每周必看页（进入按 initialNumber 初始化；期号变化时网格滚回顶部；期号选择弹层打开期间禁用状态栏回顶且按钮最小高 48dp、加载中禁用；标题 w8h_weekly_title、返回 w8h_back、期号文案按 number 选择 w8h_weekly_issue_select_format 或 w8h_weekly_select_issue；顶部栏按玻璃/渐进模糊/淡出配置分别启用且在低模糊预算下停用；内容宽 = min(最大宽, resolveHomeFeedMaxContentWidth())，列数按设置与窗口宽度解析，卡片样式沿用首页卡片配置但关闭动画/玻璃/模糊、开启紧凑角标底部、非底部对齐；多列且不显示完整内容时行对齐；每周卡片宽 = (内容宽 - (外边距*2 + 间距*(列数-1))) / 列数 取至少 120dp，封面请求 spec 用低质量关闭；状态三分支：加载中居中进度、错误文案 + w8h_retry 重试按钮、网格渲染）。
let WEEKLY_SERIES_TITLE_RESOURCE = "w8h_weekly_title"
let WEEKLY_SERIES_BACK_RESOURCE = "w8h_back"
let WEEKLY_SERIES_ISSUE_SELECT_FMT = "w8h_weekly_issue_select_format"
let WEEKLY_SERIES_SELECT_ISSUE_RESOURCE = "w8h_weekly_select_issue"
let WEEKLY_SERIES_RETRY_RESOURCE = "w8h_retry"
let WEEKLY_SERIES_PERIOD_BUTTON_MIN_HEIGHT_DP: Float = 48
let WEEKLY_SERIES_MIN_CARD_WIDTH_DP: Float = 120

func resolveWeeklySeriesTitleActionResourceSpec(number: Int?) -> String {
    number == nil ? WEEKLY_SERIES_SELECT_ISSUE_RESOURCE : WEEKLY_SERIES_ISSUE_SELECT_FMT
}

func shouldEnableWeeklyPeriodButtonSpec(loading: Bool) -> Bool {
    !loading
}

func shouldScrollWeeklyGridToTopSpec(numberChanged: Bool) -> Bool {
    numberChanged
}

func shouldEnableWeeklyStatusBarScrollSpec(showPeriods: Bool) -> Bool {
    !showPeriods
}

func resolveWeeklyContentWidthSpec(maxWidth: Float, feedMaxContentWidth: Float) -> Float {
    min(maxWidth, feedMaxContentWidth)
}

func resolveWeeklyCardWidthDpSpec(contentWidth: Float, gridColumns: Int, outerPaddingDp: Float, itemSpacingDp: Float) -> Float {
    let columns = max(gridColumns, 1)
    let totalSpacing = outerPaddingDp * 2 + itemSpacingDp * Float(max(columns - 1, 0))
    return max((contentWidth - totalSpacing) / Float(columns), WEEKLY_SERIES_MIN_CARD_WIDTH_DP)
}

func shouldAlignWeeklyRowsSpec(gridColumns: Int, showFullVideoCardContent: Bool) -> Bool {
    gridColumns > 1 && !showFullVideoCardContent
}

func resolveWeeklyCardTitleMinLinesSpec(alignRows: Bool, cardLayoutTitleMaxLines: Int, cardLayoutTitleMinLines: Int) -> Int {
    alignRows ? cardLayoutTitleMaxLines : cardLayoutTitleMinLines
}

func resolveWeeklyBodyKindSpec(isLoading: Bool, error: String?) -> String {
    if isLoading { return "loading" }
    if error != nil { return "error" }
    return "grid"
}

func shouldUseWeeklyHazeSpec(headerBlurEnabled: Bool, lowBlurBudget: Bool, renderEffectBackedSupported: Bool) -> Bool {
    headerBlurEnabled && !lowBlurBudget && renderEffectBackedSupported
}

func shouldRequestWeeklyProgressiveBlurSpec(progressiveTopBlurEnabled: Bool, headerBlurEnabled: Bool, lowBlurBudget: Bool) -> Bool {
    progressiveTopBlurEnabled && !headerBlurEnabled && !lowBlurBudget
}

func shouldUseWeeklyProgressiveFadeSpec(progressiveTopFadeEnabled: Bool, headerBlurEnabled: Bool) -> Bool {
    progressiveTopFadeEnabled && !headerBlurEnabled
}

func shouldUseWeeklyChromeActiveSpec(hazeActive: Bool, progressiveActive: Bool, fadeActive: Bool) -> Bool {
    hazeActive || progressiveActive || fadeActive
}

func resolveWeeklyCardAnimationFlagsSpec() -> (animationEnabled: Bool, glassEnabled: Bool, blurEnabled: Bool) {
    (false, false, false)
}

func shouldUseWeeklyLowQualityCoverSpec() -> Bool {
    false
}

func resolveWeeklyGridItemKeySpec(videoBvid: String) -> String {
    videoBvid
}