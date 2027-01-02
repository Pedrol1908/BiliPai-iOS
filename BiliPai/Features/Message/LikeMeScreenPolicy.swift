import Foundation

/// 上游 message/feed/LikeMeScreen.kt 的 Swift 对照：赞我的消息流（最新/全部双列表、按 id 保序去重合并、cursor/isEnd 分页与刷新/更多状态）。
struct LikeMeFeedStateSpec: Equatable {
    var isLoading: Bool
    var isRefreshing: Bool
    var isLoadingMore: Bool
    var latestItemCount: Int
    var totalItemCount: Int
    var cursor: Int64?
    var cursorTime: Int64?
    var hasMore: Bool
    var errorMessage: String?
    var operationBusy: Bool
    var loadMoreError: String?
}

func mergeLikeFeedItems(existing: [(id: Int64, label: String)], incoming: [(id: Int64, label: String)]) -> [(id: Int64, label: String)] {
    var seen = Set<Int64>()
    var result: [(id: Int64, label: String)] = []
    for item in existing + incoming where seen.insert(item.id).inserted { result.append(item) }
    return result
}

func resolveLikeMeHasMore(cursorIsEnd: Bool?, loadedCount: Int) -> Bool { cursorIsEnd != true && loadedCount > 0 }

func resolveLikeMeFeedStateSpec(latestCount: Int, totalCount: Int, cursorId: Int64?, cursorTime: Int64?, cursorIsEnd: Bool?, operationBusy: Bool, loadMoreError: String?) -> LikeMeFeedStateSpec {
    LikeMeFeedStateSpec(isLoading: false, isRefreshing: false, isLoadingMore: false, latestItemCount: max(latestCount, 0), totalItemCount: max(totalCount, 0), cursor: cursorId, cursorTime: cursorTime, hasMore: resolveLikeMeHasMore(cursorIsEnd: cursorIsEnd, loadedCount: totalCount), errorMessage: nil, operationBusy: operationBusy, loadMoreError: loadMoreError)
}