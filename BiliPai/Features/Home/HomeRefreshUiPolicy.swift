import Foundation

/// 上游 HomeRefreshUiPolicy.kt 的 Swift 对照：首页刷新事件/分页翻页/基线新增/旧内容分隔与后台自动刷新门控。
let OLD_CONTENT_DIVIDER_CONTAINER_ALPHA: Float = 0.72
let HOME_BACKGROUND_AUTO_REFRESH_TIMEOUT_MS: Int64 = 30 * 60 * 1000
let HOME_FOREGROUND_AUTO_REFRESH_WINDOW_MS: Int64 = 5000

enum HomeRefreshUiPolicy {
    static func shouldHandleRefreshNewItemsEvent(refreshKey: Int64, handledKey: Int64) -> Bool {
        if refreshKey <= 0 { return false }
        return refreshKey > handledKey
    }

    static func resolvePagedFeedPageToFetch(isLoadMore: Bool, isManualRefresh: Bool, currentPageIndex: Int, advanceOnManualRefresh: Bool) -> Int {
        if isLoadMore { return currentPageIndex + 1 }
        if isManualRefresh && advanceOnManualRefresh { return max(currentPageIndex + 1, 1) }
        return 1
    }

    static func shouldAdvancePagedFeedOnManualRefresh(category: HomeCategory, popularSubCategory: PopularSubCategory) -> Bool {
        switch category {
        case .recommend, .follow, .live: return false
        case .popular: return popularSubCategory == .comprehensive
        default: return category != .other
        }
    }

    static func resolvePagedFeedPageIndexAfterFetch(isLoadMore: Bool, isManualRefresh: Bool, advanceOnManualRefresh: Bool, pageToFetch: Int, incomingCount: Int, previousPageIndex: Int, preserveLoadedPages: Bool = false) -> Int {
        if preserveLoadedPages { return previousPageIndex }
        if isLoadMore { return incomingCount > 0 ? previousPageIndex + 1 : previousPageIndex }
        if isManualRefresh && advanceOnManualRefresh { return incomingCount > 0 ? pageToFetch : 0 }
        return 1
    }

    static func resolveHomeFollowRefreshNewItemsCount(usedUpdateBaseline: Bool, apiUpdateNum: Int, insertedVideoCount: Int) -> Int? {
        if !usedUpdateBaseline { return nil }
        if apiUpdateNum <= 0 { return 0 }
        return max(insertedVideoCount, 0)
    }

    static func shouldFullReplaceFollowFeedAfterBaselineProbe(incrementalRefreshEnabled: Bool, apiUpdateNum: Int) -> Bool {
        !incrementalRefreshEnabled && apiUpdateNum > 0
    }

    static func shouldShowRecommendOldContentDivider(currentCategory: HomeCategory, refreshNewItemsKey: Int64, revealedRefreshKey: Int64, anchorBvid: String?, oldContentStartIndex: Int?, refreshTipVisible: Bool = true) -> Bool {
        if !refreshTipVisible || currentCategory != .recommend { return false }
        if refreshNewItemsKey <= 0 || revealedRefreshKey != refreshNewItemsKey { return false }
        return (anchorBvid != nil && !anchorBvid!.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) || (oldContentStartIndex != nil && oldContentStartIndex! > 0)
    }

    static func resolveHomeRefreshKeptOldItemCount(oldCount: Int, threshold: Int = 200, keepCount: Int = 50) -> Int {
        oldCount > threshold ? keepCount : oldCount
    }

    static func resolveForegroundAutoRefreshCategory(entry: HomePagerTabEntry) -> HomeCategory? {
        guard case .category(let category) = entry else { return nil }
        if category == .live || category == .anime { return nil }
        return category
    }

    static func shouldMarkPendingForegroundAutoRefresh(homeFeedActivated: Bool, homeRouteActive: Bool, enteredBackgroundAtElapsedMs: Int64?, nowElapsedMs: Int64, timeoutMs: Int64? = HOME_BACKGROUND_AUTO_REFRESH_TIMEOUT_MS) -> Bool {
        if !homeFeedActivated || !homeRouteActive { return false }
        guard let entered = enteredBackgroundAtElapsedMs, let timeout = timeoutMs else { return false }
        return nowElapsedMs - entered >= timeout
    }

    static func shouldConsumePendingForegroundAutoRefresh(pendingDeadlineElapsedMs: Int64?, nowElapsedMs: Int64, homeFeedActivated: Bool, isTopLevelActive: Bool, pageOnScreen: Bool, homeFeedWorkAllowed: Bool, isReturningFromVideoDetail: Bool, videoCardReturnGestureInProgress: Bool, category: HomeCategory, isLoading: Bool, isRefreshing: Bool) -> Bool {
        guard let deadline = pendingDeadlineElapsedMs, nowElapsedMs <= deadline else { return false }
        if !homeFeedActivated || !isTopLevelActive || !pageOnScreen || !homeFeedWorkAllowed { return false }
        if isReturningFromVideoDetail || videoCardReturnGestureInProgress { return false }
        if resolveForegroundAutoRefreshCategory(entry: .category(category)) == nil { return false }
        return !isLoading && !isRefreshing
    }
}