import Foundation

/// 上游 message/feed/AtMeScreen.kt 的 Swift 对照：@我的消息流（游标与 isEnd 的分页判定、刷新/加载更多/操作忙碌状态、账号切换重置）。
struct AtMeFeedStateSpec: Equatable {
    var isLoading: Bool
    var isRefreshing: Bool
    var isLoadingMore: Bool
    var itemCount: Int
    var cursor: Int64?
    var cursorTime: Int64?
    var hasMore: Bool
    var errorMessage: String?
    var operationBusy: Bool
    var loadMoreError: String?
}

func resolveAtMeHasMore(cursorIsEnd: Bool?, loadedCount: Int) -> Bool { cursorIsEnd != true && loadedCount > 0 }

func resolveAtMeFeedStateAfterLoad(items: [(id: Int64, time: Int64)], cursorId: Int64?, cursorTime: Int64?, cursorIsEnd: Bool?, operationBusy: Bool, loadMoreError: String?) -> AtMeFeedStateSpec {
    let first = items.first
    let last = items.last
    return AtMeFeedStateSpec(isLoading: false, isRefreshing: false, isLoadingMore: false, itemCount: items.count, cursor: cursorId ?? last?.id, cursorTime: cursorTime ?? last?.time, hasMore: resolveAtMeHasMore(cursorIsEnd: cursorIsEnd, loadedCount: items.count), errorMessage: nil, operationBusy: operationBusy, loadMoreError: loadMoreError)
}

func resolveAtMeErrorState(message: String?) -> String? {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "加载失败" : trimmed
}