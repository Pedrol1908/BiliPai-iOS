import Foundation

/// 上游 HistoryFilterPolicy.kt 的 Swift 对照：历史内容筛选、分页加载更多与 Pager 状态同步判定。
enum HistoryContentFilter: String, CaseIterable {
    case all, video, pgc, live, article
    var label: String {
        switch self { case .all: return "全部"; case .video: return "视频"; case .pgc: return "番剧"; case .live: return "直播"; case .article: return "专栏" }
    }
}
enum HistoryBusiness: String, Equatable { case archive, pgc, live, article, cheese, unknown }
struct HistoryFilterVideo: Equatable { let id: String; let business: HistoryBusiness? }

enum HistoryFilterPolicy {
    static func resolveHistoryListType(filter: HistoryContentFilter) -> String? {
        switch filter { case .all: return nil; case .video: return "archive"; case .pgc: return nil; case .live: return "live"; case .article: return "article" }
    }

    static func filterHistoryItemsByContent(items: [HistoryFilterVideo], filter: HistoryContentFilter) -> [HistoryFilterVideo] {
        if filter == .all { return items }
        return items.filter { video in
            switch video.business {
            case .pgc: return filter == .pgc
            case .live: return filter == .live
            case .article: return filter == .article
            case .cheese, .archive, .unknown, nil: return filter == .video
            }
        }
    }

    static func shouldLoadMoreHistoryFilterResults(filter: HistoryContentFilter, filteredItemCount: Int, hasMore: Bool, isLoading: Bool) -> Bool {
        filter != .all && filteredItemCount == 0 && hasMore && !isLoading
    }

    static func resolveSettledHistoryFilter(filters: [HistoryContentFilter], settledPage: Int, isScrollInProgress: Bool, isTabSelectionInProgress: Bool) -> HistoryContentFilter? {
        if isScrollInProgress || isTabSelectionInProgress { return nil }
        return filters.indices.contains(settledPage) ? filters[settledPage] : nil
    }

    static func shouldSyncHistoryPagerToTarget(currentPage: Int, currentPageOffsetFraction: Float, targetPage: Int, isTabSelectionInProgress: Bool) -> Bool {
        isTabSelectionInProgress || currentPage != targetPage || abs(currentPageOffsetFraction) > 0.001
    }
}