import Foundation

/// 上游 bangumi/BangumiHubViewModel.kt 的 Swift 对照：番剧中心 ViewModel（通用分页状态 items/page=0/hasMore=true/isLoading=false/isRefreshing=false/isLoadingMore=false/error 可空；时间线状态 days/isLoading/isRefreshing/error；主页状态含 推荐/追番 分页与 followTotal 时间线；索引状态含条件、已选参数、条件加载与错误、是否展开、结果分页；追番管理状态含内容分页、选中 id 集、是否选择中、是否变更中；搜索状态 query、分类默认 BANGUMI、结果分页；Hub 状态含 isLoggedIn、accountGeneration 取账号身份 generation、channel 默认 BANGUMI、page 默认 HOME 与 pageBeforeSearch、homeStates 按频道、indexCategory 与 indexCategories 映射（BANGUMI→BANGUMI，CINEMA→CINEMA_ALL）、followStatus 默认 WATCHING、followStates 按 频道+状态、search、showPgcTimeline 默认 true；账号作用域请求 AccountScopedRequests 隔离账号切换；分页守卫与错误文案用 localizedString）。
struct BangumiPagedStateSpec: Equatable {
    var itemCount: Int = 0
    var page: Int = 0
    var hasMore: Bool = true
    var isLoading: Bool = false
    var isRefreshing: Bool = false
    var isLoadingMore: Bool = false
    var error: String? = nil
}

let BANGUMI_HUB_DEFAULT_PAGE = "HOME"
let BANGUMI_HUB_FOLLOW_PAGE_SENTINEL = "HOME"
let BANGUMI_HUB_DEFAULT_CHANNEL = "BANGUMI"
let BANGUMI_HUB_DEFAULT_FOLLOW_STATUS = "WATCHING"

func resolveBangumiHubDefaultChannelSpec() -> String {
    BANGUMI_HUB_DEFAULT_CHANNEL
}

func resolveBangumiIndexCategoryForChannelSpec(channel: String) -> String {
    channel == "CINEMA" ? "CINEMA_ALL" : "BANGUMI"
}

func shouldSkipBangumiPagedLoadSpec(isLoading: Bool, hasMore: Bool, isRefreshing: Bool) -> Bool {
    isLoading || !hasMore || isRefreshing
}

func resolveBangumiPagedNextPageSpec(currentPage: Int) -> Int {
    currentPage + 1
}

func shouldResetBangumiPagedOnRefreshSpec(isRefresh: Bool) -> Bool {
    isRefresh
}

func resolveBangumiTimelineToggleSpec(showPgcTimeline: Bool) -> Bool {
    !showPgcTimeline
}

func shouldShowBangumiPgcTimelineSpec(showPgcTimeline: Bool) -> Bool {
    showPgcTimeline
}

func resolveBangumiSearchPageBeforeSpec(enteringSearch: Bool, currentPageBefore: String, currentPage: String) -> String {
    enteringSearch ? currentPage : currentPageBefore
}

func shouldAllowBangumiIndexExpandSpec(hasConditions: Bool) -> Bool {
    hasConditions
}

func resolveBangumiFollowSelectionSpec(isSelecting: Bool, selectedCount: Int, total: Int) -> Bool {
    isSelecting && selectedCount > 0 && selectedCount <= total
}

func shouldDisableBangumiMutatingSpec(isMutating: Bool) -> Bool {
    isMutating
}

func resolveBangumiHubAccountGenerationSpec(currentGeneration: Int64) -> Int64 {
    currentGeneration
}

func shouldResetBangumiHubOnAccountChangeSpec(generationChanged: Bool) -> Bool {
    generationChanged
}

func resolveBangumiIndexSelectedParamsSpec(_ params: [String: String]) -> [String: String] {
    params
}

func shouldShowBangumiFollowTotalSpec(total: Int?) -> Bool {
    total != nil
}

func resolveBangumiSearchResultsKeySpec(query: String, category: String) -> String {
    "\(category)|\(query)"
}

func shouldEnterBangumiSearchPageSpec(hasQuery: Bool) -> Bool {
    hasQuery
}

func resolveBangumiHubFollowStateKeySpec(channel: String, status: String) -> String {
    "\(channel)|\(status)"
}

func shouldKeepBangumiPageBeforeSearchSpec() -> Bool {
    true
}

func resolveBangumiIndexConditionErrorSpec(error: String?) -> String? {
    error
}

func shouldRefreshBangumiHomeOnResumeSpec(isResumed: Bool) -> Bool {
    isResumed
}

func resolveBangumiPagedLoadingKindSpec(isRefreshing: Bool, isLoadingMore: Bool) -> String {
    if isRefreshing { return "refreshing" }
    return isLoadingMore ? "loadMore" : "initial"
}

func shouldKeepBangumiFollowSelectionAfterMutationSpec(cleared: Bool) -> Bool {
    !cleared
}

func resolveBangumiIndexCategoryKeysSpec() -> [String] {
    ["BANGUMI", "CINEMA_ALL"]
}

func shouldReloadBangumiSearchOnCategoryChangeSpec(categoryChanged: Bool) -> Bool {
    categoryChanged
}

func resolveBangumiHubDefaultStateKindSpec() -> String {
    "BangumiHubUiState()"
}

func shouldUseAccountScopedRequestsSpec() -> Bool {
    true
}

func resolveBangumiHubChannelsSpec() -> [String] {
    ["BANGUMI", "CINEMA"]
}

func resolveBangumiHubPagesSpec() -> [String] {
    ["HOME", "INDEX", "FOLLOW", "SEARCH"]
}

func shouldCloseBangumiIndexConditionSheetSpec(isExpanded: Bool) -> Bool {
    isExpanded
}

func resolveBangumiFollowMutationTargetCountSpec(selectedCount: Int) -> Int {
    max(selectedCount, 0)
}

func shouldResetBangumiIndexOnChannelChangeSpec(channelChanged: Bool) -> Bool {
    channelChanged
}
func resolveBangumiHubErrorTextSpec(serverMessage: String, fallback: String) -> String {
    serverMessage.trimmingCharacters(in: .whitespaces).isEmpty ? fallback : serverMessage
}
func shouldKeepBangumiSearchQuerySpec() -> Bool {
    true
}
func shouldPreloadBangumiTimelineSpec() -> Bool {
    true
}
func shouldUseCacheForBangumiHomeSpec(hasCache: Bool) -> Bool {
    hasCache
}
func shouldEmitBangumiErrorsToUiSpec() -> Bool {
    true
}
func resolveBangumiHomeStateChannelKeySpec(channel: String) -> String {
    channel
}
func shouldClearBangumiFollowSelectionOnExitSpec() -> Bool {
    true
}
func shouldAllowBangumiIndexApplySpec(hasSelection: Bool) -> Bool {
    hasSelection
}
func shouldGuardBangumiLoadMoreByRefreshSpec() -> Bool {
    true
}
func shouldFetchBangumiIndexConditionsOnceSpec(loaded: Bool) -> Bool {
    !loaded
}
func resolveBangumiHubMutatingFlagSpec(isMutating: Bool) -> Bool {
    isMutating
}
func shouldShowBangumiSearchEmptySpec(resultCount: Int, isLoading: Bool) -> Bool {
    resultCount == 0 && !isLoading
}
func shouldKeepBangumiHubChannelSelectionSpec() -> Bool {
    true
}
func shouldCancelBangumiPagedJobOnNewRequestSpec() -> Bool {
    true
}