import Foundation

/// 上游 bangumi/BangumiViewModel.kt 的 Swift 对照：番剧 ViewModel 状态机（列表态 Loading/Success(items, hasMore=true, isRefreshing=false)/Error；详情态 Loading/Success(detail)/Error；时间表态 Loading/Success(days)/Error；搜索态 Idle/Loading/Success(items, hasMore=true, keyword="")/Error；我的追番态 Loading/Success(items, hasMore=true, total 可空)/Error；显示模式 LIST（默认）/TIMELINE/MY_FOLLOW/SEARCH；追番会话按 currentBangumiFollowSession 获取；分页/刷新/重试互斥门控，新请求取消旧任务，失败用 localizedString 文案）。
let BANGUMI_DISPLAY_MODE_DEFAULT = "LIST"

enum BangumiDisplayModeSpec: String {
    case list = "LIST"
    case timeline = "TIMELINE"
    case myFollow = "MY_FOLLOW"
    case search = "SEARCH"
}

func resolveBangumiDisplayModeDefaultSpec() -> String {
    BANGUMI_DISPLAY_MODE_DEFAULT
}

func resolveBangumiListSuccessSpec(itemCount: Int, hasMore: Bool, isRefreshing: Bool) -> String {
    isRefreshing ? "successRefreshing" : (hasMore ? "successHasMore" : "successDone")
}

func shouldAllowBangumiLoadMoreSpec(isLoading: Bool, hasMore: Bool) -> Bool {
    !isLoading && hasMore
}

func shouldRestartBangumiLoadSpec(reset: Bool, isLoading: Bool) -> Bool {
    reset || !isLoading
}

func resolveBangumiSearchStateKeySpec(keyword: String, hasMore: Bool) -> String {
    "\(hasMore ? "more" : "end")|\(keyword)"
}

func shouldSkipBangumiSearchSpec(keyword: String) -> Bool {
    keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveBangumiTimelineDaysCountSpec(dayCount: Int) -> Int {
    max(dayCount, 0)
}

func resolveBangumiMyFollowTotalSpec(total: Int?, itemCount: Int) -> Int? {
    total ?? itemCount
}

func shouldKeepBangumiFollowSessionSpec(sameMedia: Bool, sameSeason: Bool) -> Bool {
    sameMedia && sameSeason
}

func resolveBangumiDetailKindSpec(hasDetail: Bool, hasError: Bool) -> String {
    if hasDetail { return "success" }
    return hasError ? "error" : "loading"
}

func shouldShowBangumiListErrorSpec(isLoading: Bool, hasItems: Bool, hasError: Bool) -> Bool {
    !isLoading && !hasItems && hasError
}

func resolveBangumiItemCountLimitSpec(pageSize: Int, page: Int) -> Int {
    max(pageSize, 0) * max(page, 1)
}

func shouldRefreshBangumiOnFollowChangedSpec(followChanged: Bool) -> Bool {
    followChanged
}

func resolveBangumiErrorFallbackResourceSpec() -> String {
    "w15_load_failed"
}

func shouldResetBangumiSearchOnModeExitSpec(mode: String) -> Bool {
    mode != "SEARCH"
}

func resolveBangumiTimelineTodayIndexSpec(dayCount: Int) -> Int {
    dayCount > 0 ? min(5, dayCount - 1) : 0
}

func shouldAppendBangumiDetailExtrasSpec(hasDetail: Bool) -> Bool {
    hasDetail
}

func resolveBangumiFollowAddResultSpec(success: Bool) -> String {
    success ? "followed" : "failed"
}

func shouldUseBangumiFollowSessionForFollowSpec(hasSession: Bool) -> Bool {
    hasSession
}

func resolveBangumiInitialModeSpec() -> String {
    BANGUMI_DISPLAY_MODE_DEFAULT
}

func shouldCancelBangumiRequestOnClearedSpec() -> Bool {
    true
}

func resolveBangumiRefreshingFlagSpec(isRefreshAction: Bool, isLoading: Bool) -> Bool {
    isRefreshAction && isLoading
}

func shouldKeepBangumiListOnRefreshFailureSpec(hasItems: Bool) -> Bool {
    hasItems
}

func resolveBangumiListCacheKeySpec(mode: String, page: Int) -> String {
    "\(mode):\(page)"
}

func shouldReuseBangumiDetailSpec(sameSeasonId: Bool) -> Bool {
    sameSeasonId
}

func resolveBangumiTimelineTypeParamSpec() -> Int {
    1
}