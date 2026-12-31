import Foundation

/// 上游 CommonListPaginationPolicy.kt 的 Swift 对照：通用列表加载更多归属、分页快照与渲染 key 去重。
enum CommonListLoadMoreOwner: Equatable { case none, favorite, history, likedVideos, seasonSeriesDetail }
struct CommonListPaginationSnapshot: Equatable { let hasMore: Bool; let isLoadingMore: Bool }

enum CommonListPaginationPolicy {
    static func resolveOwner(isSubscribedBrowse: Bool, hasFavoriteViewModel: Bool, hasHistoryViewModel: Bool, hasLikedVideosViewModel: Bool = false, hasSeasonSeriesDetailViewModel: Bool) -> CommonListLoadMoreOwner {
        if isSubscribedBrowse { return .none }
        if hasFavoriteViewModel { return .favorite }
        if hasHistoryViewModel { return .history }
        if hasLikedVideosViewModel { return .likedVideos }
        if hasSeasonSeriesDetailViewModel { return .seasonSeriesDetail }
        return .none
    }

    static func resolveSnapshot(owner: CommonListLoadMoreOwner, favoriteHasMore: Bool, favoriteIsLoadingMore: Bool, historyHasMore: Bool, historyIsLoadingMore: Bool, likedVideosHasMore: Bool = false, likedVideosIsLoadingMore: Bool = false, seasonDetailHasMore: Bool, seasonDetailIsLoadingMore: Bool) -> CommonListPaginationSnapshot {
        switch owner {
        case .favorite: return CommonListPaginationSnapshot(hasMore: favoriteHasMore, isLoadingMore: favoriteIsLoadingMore)
        case .history: return CommonListPaginationSnapshot(hasMore: historyHasMore, isLoadingMore: historyIsLoadingMore)
        case .likedVideos: return CommonListPaginationSnapshot(hasMore: likedVideosHasMore, isLoadingMore: likedVideosIsLoadingMore)
        case .seasonSeriesDetail: return CommonListPaginationSnapshot(hasMore: seasonDetailHasMore, isLoadingMore: seasonDetailIsLoadingMore)
        case .none: return CommonListPaginationSnapshot(hasMore: false, isLoadingMore: false)
        }
    }

    static func resolveRenderKeys(itemKeys: [String]) -> [String] {
        let normalized = itemKeys.enumerated().map { index, key in key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "common-list-item-\(index)" : key }
        var totals: [String: Int] = [:]
        for key in normalized { totals[key, default: 0] += 1 }
        var seen: [String: Int] = [:]
        return normalized.map { key in
            if totals[key] == 1 { return key }
            let occurrence = seen[key, default: 0]
            seen[key] = occurrence + 1
            return "\(key)#\(occurrence)"
        }
    }
}