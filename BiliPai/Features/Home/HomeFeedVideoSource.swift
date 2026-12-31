import Foundation

/// 上游 HomeFeedVideoSource.kt 的 Swift 对照：推荐刷新索引、首页分类信息流类型、flush 场景与分页大小。
let HOME_FEED_FLUSH_DEFAULT = 0
let HOME_FEED_FLUSH_PULL_UP = 1
let HOME_FEED_FLUSH_PULL_DOWN = 2

enum HomeFeedKind: Equatable {
    case homeRecommend, homeRank, homePopular, homeRegion
}

enum HomeFeedVideoSourcePolicy {
    static func resolveRecommendFeedRequestIndex(isLoadMore: Bool, isManualRefresh: Bool, currentRefreshIndex: Int) -> Int {
        (isLoadMore || isManualRefresh) ? currentRefreshIndex + 1 : 0
    }

    static func toFeedKind(category: HomeCategory, popularSubCategory: PopularSubCategory? = nil) -> HomeFeedKind {
        if category == .recommend { return .homeRecommend }
        if category == .popular { return popularSubCategory == .ranking ? .homeRank : .homePopular }
        return .homeRegion
    }

    static func shouldAdvanceRecommendFeedRequestIndex(category: HomeCategory, isLoadMore: Bool, isManualRefresh: Bool, validVideoCount: Int) -> Bool {
        category == .recommend && (isLoadMore || isManualRefresh) && validVideoCount > 0
    }

    static func resolveHomeFeedFlush(isLoadMore: Bool, isManualRefresh: Bool) -> Int {
        if isLoadMore { return HOME_FEED_FLUSH_PULL_UP }
        if isManualRefresh { return HOME_FEED_FLUSH_PULL_DOWN }
        return HOME_FEED_FLUSH_DEFAULT
    }

    static func resolveHomeFeedPageSize(columns: Int) -> Int {
        min(max(columns * 3 + 2, 10), 30)
    }
}