import Foundation

/// 上游 category/CategoryScreen.kt 的 Swift 对照：分区视频页（CategoryUiState 默认 tid 0、空列表、非加载、非刷新、无错误、generation 0；分类缓存为访问序 LRU 上限 4，每项保存 状态/下一页/是否还有；loadCategory 在同 tid 且任务在飞或已缓存时直接返回，否则递增 generation、取消旧任务、切 tid 并从缓存恢复（nextPage/hasMore 与 isLoading/isRefreshing 置 false、generation 刷新）或重置加载；loadVideos 非重置时刷新中拦截，非刷新且（加载中或无更多）拦截；刷新从第 1 页起；任何新请求都取消旧任务并递增 generation）。
let CATEGORY_CACHE_MAX_ENTRIES = 4
let CATEGORY_DEFAULT_TID = 0
let CATEGORY_DEFAULT_PAGE = 1

struct CategoryUiStateSpec: Equatable {
    var tid: Int = 0
    var isLoading: Bool = false
    var isRefreshing: Bool = false
    var error: String? = nil
    var generation: Int64 = 0
}

struct CategoryCachedStateSpec: Equatable {
    let nextPage: Int
    let hasMore: Bool
    let generation: Int64
}

func shouldSkipCategoryLoadSpec(currentTid: Int, requestedTid: Int, loadJobActive: Bool, hasCached: Bool) -> Bool {
    currentTid == requestedTid && (loadJobActive || hasCached)
}

func resolveCategoryCacheEvictionSpec(entryCount: Int) -> Bool {
    entryCount > CATEGORY_CACHE_MAX_ENTRIES
}

func resolveCategoryPageToLoadSpec(isRefresh: Bool, currentPage: Int) -> Int {
    isRefresh ? CATEGORY_DEFAULT_PAGE : currentPage
}

func shouldSkipCategoryVideoRequestSpec(isReset: Bool, isRefreshing: Bool, isLoading: Bool, hasMore: Bool, isRefresh: Bool) -> Bool {
    if isReset { return false }
    if isRefreshing { return true }
    if isRefresh { return false }
    return isLoading || !hasMore
}

func resolveCategoryGenerationNextSpec(current: Int64) -> Int64 {
    current + 1
}

func resolveCategoryCachedRestoreStateSpec(tid: Int, isLoading: Bool, isRefreshing: Bool, generation: Int64) -> CategoryUiStateSpec {
    CategoryUiStateSpec(tid: tid, isLoading: false, isRefreshing: false, error: nil, generation: generation)
}

func resolveCategoryNextPageSpec(currentPage: Int, pageSize: Int, total: Int?) -> (nextPage: Int, hasMore: Bool) {
    let next = currentPage + 1
    guard let total = total, total > 0 else { return (next, true) }
    return (next, currentPage * pageSize < total)
}

func shouldAppendCategoryVideosSpec(isRefresh: Bool) -> Bool {
    !isRefresh
}

func shouldShowCategorySkeletonSpec(isLoading: Bool, hasVideos: Bool) -> Bool {
    isLoading && !hasVideos
}

func shouldShowCategoryErrorSpec(error: String?, hasVideos: Bool) -> Bool {
    error != nil && !hasVideos
}

func shouldEnableCategoryBackToTopSpec(showScrollToTop: Bool) -> Bool {
    showScrollToTop
}

func resolveCategoryRefreshReplacementSpec() -> String {
    "replace"
}

func shouldUseIndexedCategoryKeySpec(index: Int, bvid: String) -> String {
    "\(index):\(bvid)"
}

func shouldCancelCategoryJobOnNewRequestSpec() -> Bool {
    true
}

func resolveCategoryInitialStateSpec() -> CategoryUiStateSpec {
    CategoryUiStateSpec()
}

func resolveCategoryCardStyleKindSpec(isSingleColumnHorizontal: Bool) -> String {
    isSingleColumnHorizontal ? "horizontalSingleColumn" : "standard"
}

func shouldPreserveCategoryCacheOnRefreshSpec() -> Bool {
    false
}

func resolveCategoryLoadMoreTriggerSpec(hasMore: Bool, isLoading: Bool) -> Bool {
    hasMore && !isLoading
}