import Foundation

/// 上游 search/SearchViewModel.kt 的 Swift 对照：搜索 ViewModel（AndroidViewModel 绑定 AppDatabase 与搜索历史事务；SearchUiState 默认 query 空、submittedQuery=query.trim、recordSearchHistory=true、globalPrivacyMode=false、isSearching=false、showResults=false、sessionId=0、searchType=ALL、各类结果列表（视频/UP 主/番剧/赛事/活动/直播/直播用户/专栏/话题/图文）空、热门/历史/建议空、defaultSearchHint 空；草稿输入不改变已提交结果归属；会话 id 递增区分请求；分页按 SearchType 与各自排序枚举（SearchOrder/SearchDuration/SearchLiveOrder/SearchArticleCategory/SearchPhotoCategory/SearchOrderSort/SearchUpOrder/SearchUserType）；时长选择用 toggleSearchDurationSelection；视频去重键用 resolveSearchVideoMergeKey 并接入插件标签过滤 filterVideoTagMatchesCachedAndPrefetch/FromCache；搜索错误用 toUserFriendlyMessage；含搜索纠正词与相关查询字段；隐私模式不写历史）。
let SEARCH_DEFAULT_TYPE = "ALL"
let SEARCH_SESSION_ID_INITIAL: Int64 = 0

struct SearchUiStateSpec: Equatable {
    var query: String = ""
    var submittedQuery: String = ""
    var recordSearchHistory: Bool = true
    var globalPrivacyMode: Bool = false
    var isSearching: Bool = false
    var showResults: Bool = false
    var searchSessionId: Int64 = 0
    var searchType: String = "ALL"
    var videoCount: Int = 0
    var upCount: Int = 0
    var bangumiCount: Int = 0
    var liveCount: Int = 0
    var articleCount: Int = 0
    var topicCount: Int = 0
    var photoCount: Int = 0
    var suggestionCount: Int = 0
}

func resolveSearchSubmittedQuerySpec(query: String) -> String {
    query.trimmingCharacters(in: .whitespacesAndNewlines)
}

func shouldRecordSearchHistorySpec(privacyMode: Bool, recordEnabled: Bool) -> Bool {
    !privacyMode && recordEnabled
}

func shouldSubmitEmptySearchQuerySpec(query: String) -> Bool {
    query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveSearchSessionIdNextSpec(current: Int64) -> Int64 {
    current + 1
}

func shouldApplySearchResponseSpec(responseSessionId: Int64, currentSessionId: Int64) -> Bool {
    responseSessionId == currentSessionId
}

func shouldUseSearchDraftForResultsSpec(draftChanged: Bool, submittedQuery: String, draft: String) -> Bool {
    false
}

func resolveSearchDurationToggleSpec(selected: [String], duration: String) -> [String] {
    selected.contains(duration) ? selected.filter { $0 != duration } : selected + [duration]
}

func resolveSearchVideoMergeKeySpec(bvid: String, aid: Int64) -> String {
    !bvid.isEmpty ? bvid : String(aid)
}

func shouldFilterSearchVideosByPluginSpec(pluginEnabled: Bool) -> Bool {
    pluginEnabled
}

func resolveSearchTypeKeysSpec() -> [String] {
    ["ALL", "VIDEO", "BANGUMI", "LIVE", "USER", "ARTICLE", "TOPIC", "PHOTO"]
}

func resolveSearchOrderKeysSpec() -> [String] {
    ["TOTALRANK", "CLICK", "PUBDATE", "DM", "STOW"]
}

func resolveSearchDurationKeysSpec() -> [String] {
    ["ALL", "UNDER_10_MIN", "10_TO_30_MIN", "30_TO_60_MIN", "OVER_60_MIN"]
}

func shouldShowSearchResultsSpec(showResults: Bool, submittedQuery: String) -> Bool {
    showResults && !submittedQuery.isEmpty
}

func resolveSearchHistoryLimitSpec() -> Int {
    20
}

func shouldClearSearchOnQueryChangeSpec(queryBecameEmpty: Bool) -> Bool {
    queryBecameEmpty
}

func resolveSearchErrorTextSpec(raw: String?, fallback: String) -> String {
    guard let r = raw, !r.trimmingCharacters(in: .whitespaces).isEmpty else { return fallback }
    return r
}

func shouldLoadSearchMoreSpec(isSearching: Bool, hasMore: Bool) -> Bool {
    !isSearching && hasMore
}

func shouldRecordHistoryOnSubmitSuccessSpec(success: Bool, privacyMode: Bool) -> Bool {
    success && !privacyMode
}

func shouldSearchSuggestionsSpec(query: String) -> Bool {
    !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldClearSearchResultsOnTypeSwitchSpec(typeChanged: Bool) -> Bool {
    typeChanged
}

func resolveSearchDefaultHintSpec(stored: String, fallback: String) -> String {
    stored.isEmpty ? fallback : stored
}

func shouldKeepSearchHistoryOnPrivacyModeSpec() -> Bool {
    false
}

func shouldUseSearchCorrectionSpec(correction: String?) -> Bool {
    guard let c = correction else { return false }
    return !c.trimmingCharacters(in: .whitespaces).isEmpty
}

func shouldShowSearchRelatedQueriesSpec(count: Int) -> Bool {
    count > 0
}

func shouldResetSearchWhenSessionChangesSpec() -> Bool {
    true
}

func resolveSearchUpOrderKeysSpec() -> [String] {
    ["TOTALRANK", "FANS", "ARCHIVE"]
}

func resolveSearchLiveOrderKeysSpec() -> [String] {
    ["TOTALRANK", "ONLINE"]
}

func shouldDebounceSearchSuggestionSpec(delayMs: Int) -> Bool {
    delayMs > 0
}

func resolveSearchSuggestionDelayMsSpec() -> Int {
    300
}

func shouldPreserveSearchStateAcrossTabsSpec() -> Bool {
    true
}
func shouldCancelPreviousSearchSpec() -> Bool {
    true
}
func shouldLoadSearchHotListOnEnterSpec() -> Bool {
    true
}
func shouldUseSearchCacheSpec(hasCache: Bool) -> Bool {
    hasCache
}
func shouldCollectSearchAnalyticsSpec() -> Bool {
    true
}
func shouldReturnToIdleOnClearSpec() -> Bool {
    true
}
func shouldUseSearchGlobalPrivacyModeSpec() -> Bool {
    true
}
func shouldMarkSearchShowResultsOnSubmitSpec() -> Bool {
    true
}
func shouldKeepSearchQueryFieldEditableSpec() -> Bool {
    true
}
func shouldDismissSearchSuggestionOnSelectSpec() -> Bool {
    true
}
func shouldRefreshSearchLiveOnResumeSpec() -> Bool {
    false
}
func resolveSearchPhotoCategoryKeysSpec() -> [String] {
    ["ALL", "DAILY", "ILLUSTRATION"]
}
func resolveSearchArticleCategoryKeysSpec() -> [String] {
    ["ALL", "ORIGINAL", "REPOST"]
}
func shouldIgnoreDuplicateSearchSubmitSpec() -> Bool {
    true
}
func shouldShowSearchSkeletonSpec(isSearching: Bool, totalCount: Int) -> Bool {
    isSearching && totalCount == 0
}
func shouldUseSearchUserTypeKeysSpec() -> [String] {
    ["ALL", "UP", "NORMAL"]
}
func shouldClearSearchEffectsOnDisposeSpec() -> Bool {
    true
}
func shouldTrackSearchTypeSwitchSpec() -> Bool {
    true
}
func shouldSubmitOnImeActionSpec() -> Bool {
    true
}
func shouldUseSearchRecordFlowFromDatabaseSpec() -> Bool {
    true
}
func resolveSearchOrderSortKeySpec() -> String {
    "SearchOrderSort"
}