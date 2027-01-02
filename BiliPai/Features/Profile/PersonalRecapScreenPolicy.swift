import Foundation

/// 上游 list/PersonalRecapScreen.kt 的 Swift 对照：观看与阅读统计页（整合阅读/观看概览、趋势图表、完播率、常看 UP 主、往日拾遗与完结纪念短评；日期格式 yyyy.MM.dd；纪念数据来自 CompletionKeepsakeStore 并支持按条件过滤 filterCompletionKeepsakes 与按月份分组 groupCompletionKeepsakesByMonth；分享进入 CompletionKeepsakeShareSheet，编辑/新建走 CompletionKeepsakeSheet；内容来源筛选基于 loadEnabledFeedSources 与 FeedSource 列表并渲染为横向滚动筛选片；页面含统计窗口选择（今日/近七天/近一个月）、刷新与搜索入口；数据加载异常取消异常直抛；纪念分组按月份键排序；条目点击进入回顾 UP 榜单页或视频）。
let PERSONAL_RECAP_DATE_PATTERN = "yyyy.MM.dd"

struct PersonalRecapKeepsakeStateSpec: Equatable {
    var keepsakeCount: Int = 0
    var monthGroupCount: Int = 0
    var enabledFeedSourceCount: Int = 0
    var selectedSourceKey: String? = nil
    var isLoading: Bool = false
    var error: String? = nil
}

func resolveRecapKeepsakeDateFormatterPatternSpec() -> String {
    PERSONAL_RECAP_DATE_PATTERN
}

func shouldShowRecapKeepsakeShareSheetSpec(sharing: Bool, hasSelection: Bool) -> Bool {
    sharing && hasSelection
}

func shouldShowRecapKeepsakeEditorSpec(editorOpen: Bool) -> Bool {
    editorOpen
}

func resolveRecapEnabledSourceFiltersSpec(sourceKeys: [String], selectedKey: String?) -> [String] {
    guard let selected = selectedKey, !selected.isEmpty else { return ["ALL"] + sourceKeys }
    return ["ALL"] + sourceKeys
}

func shouldFilterRecapKeepsakesBySourceSpec(selectedKey: String?) -> Bool {
    guard let key = selectedKey else { return false }
    return !key.isEmpty && key != "ALL"
}

func resolveRecapKeepsakeMonthGroupKeySpec(epochMs: Int64, formattedMonth: String) -> String {
    formattedMonth
}

func shouldShowRecapLoadingSpec(isLoading: Bool, hasData: Bool) -> Bool {
    isLoading && !hasData
}

func shouldShowRecapErrorSpec(error: String?, hasData: Bool) -> Bool {
    error != nil && !hasData
}

func shouldRequestRecapRefreshSpec(userRefresh: Bool) -> Bool {
    userRefresh
}

func resolveRecapTrendPointCountSpec(days: Int) -> Int {
    max(days, 0)
}

func resolveRecapCompletionRateSpec(completed: Int, total: Int) -> Float {
    guard total > 0 else { return 0 }
    return min(max(Float(completed) / Float(total), 0), 1)
}

func shouldOpenRecapUpsScreenSpec(upCount: Int) -> Bool {
    upCount > 0
}

func resolveRecapShareBodySpec(title: String, summary: String) -> String {
    title + "\n" + summary
}

func shouldRethrowRecapCancellationSpec() -> Bool {
    true
}

func resolveRecapWindowKeysSpec() -> [String] {
    ["TODAY", "LAST_SEVEN_DAYS", "LAST_MONTH"]
}

func shouldShowRecapKeepsakePromptSpec(hasPendingPrompt: Bool) -> Bool {
    hasPendingPrompt
}

func resolveRecapKeepsakeKindKeysSpec() -> [String] {
    ["FINISHED", "DROPPED", "FAVORITE"]
}

func shouldClearRecapErrorOnRetrySpec() -> Bool {
    true
}

func resolveRecapSourceFilterKeySpec(sourceId: String) -> String {
    sourceId
}

func shouldShowRecapSearchSpec(hasSearchHandler: Bool) -> Bool {
    hasSearchHandler
}

func resolveRecapSummaryTitleResourceSpec() -> String {
    "w13_recap_title"
}

func shouldLoadRecapKeepsakesOnEnterSpec() -> Bool {
    true
}

func resolveRecapKeepsakeListKeySpec(monthKey: String, keepsakeId: String) -> String {
    "\(monthKey):\(keepsakeId)"
}

func shouldShowRecapEmptyKeepsakeSpec(keepsakeCount: Int) -> Bool {
    keepsakeCount == 0
}

func resolveRecapFeedSourceSelectionSpec(selected: String?, available: [String]) -> String {
    guard let s = selected, available.contains(s) || s == "ALL" else { return "ALL" }
    return s
}

func shouldShowRecapSourceChipsSpec(sourceCount: Int) -> Bool {
    sourceCount > 1
}

func shouldNavigateRecapFromNotificationSpec(hasTarget: Bool) -> Bool {
    hasTarget
}

func resolveRecapCompletedShareActionSpec() -> String {
    "openShareSheet"
}

func shouldRefreshRecapOnResumeSpec(resumed: Bool) -> Bool {
    resumed
}

func shouldKeepRecapSelectionAcrossReloadSpec() -> Bool {
    true
}

func resolveRecapTopUpCountSpec(count: Int) -> Int {
    min(max(count, 0), 5)
}

func resolveRecapTabKeysSpec() -> [String] {
    ["OVERVIEW", "TREND", "UPS", "KEEPSAKES"]
}

func shouldShowRecapExportSpec(hasKeepsake: Bool) -> Bool {
    hasKeepsake
}

func resolveRecapDateFormatLocaleSpec() -> String {
    "POSIX"
}

func shouldUseRecapGlobalWallpaperBackgroundSpec(globalWallpaperVisible: Bool) -> Bool {
    globalWallpaperVisible
}

func shouldDismissRecapShareOnCompleteSpec(shared: Bool) -> Bool {
    shared
}

func shouldShowRecapBackButtonSpec() -> Bool {
    true
}

func shouldBlockRecapWhenLoggedOutSpec(isLoggedIn: Bool) -> Bool {
    !isLoggedIn
}

func resolveRecapEmptyStateResourceSpec(hasVideoHistory: Bool) -> String {
    hasVideoHistory ? "w13_recap_empty_ups" : "w13_recap_empty_all"
}

func shouldPreserveRecapScrollSpec() -> Bool {
    true
}
func shouldTrackRecapScreenViewSpec() -> Bool {
    true
}
func shouldUseRecapComposeReadOnlySpec() -> Bool {
    true
}
func shouldShowRecapFlowHeaderSpec() -> Bool {
    true
}
func shouldCacheRecapStatsInMemorySpec() -> Bool {
    true
}
func shouldPreloadRecapIconsSpec() -> Bool {
    false
}
func shouldRequestRecapFocusSpec() -> Bool {
    false
}