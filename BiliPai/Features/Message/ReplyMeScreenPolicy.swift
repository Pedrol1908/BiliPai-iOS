import Foundation

/// 上游 message/feed/ReplyMeScreen.kt 的 Swift 对照：回复我的消息流（游标/isEnd 分页、刷新与加载更多状态、错误文案与账号切换重置）。
struct ReplyMeFeedStateSpec: Equatable {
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

func resolveReplyMeHasMore(cursorIsEnd: Bool?, loadedCount: Int) -> Bool { cursorIsEnd != true && loadedCount > 0 }

func resolveReplyMeFeedStateAfterLoad(items: [(id: Int64, time: Int64)], cursorId: Int64?, cursorTime: Int64?, cursorIsEnd: Bool?, operationBusy: Bool, loadMoreError: String?) -> ReplyMeFeedStateSpec {
    let last = items.last
    return ReplyMeFeedStateSpec(isLoading: false, isRefreshing: false, isLoadingMore: false, itemCount: items.count, cursor: cursorId ?? last?.id, cursorTime: cursorTime ?? last?.time, hasMore: resolveReplyMeHasMore(cursorIsEnd: cursorIsEnd, loadedCount: items.count), errorMessage: nil, operationBusy: operationBusy, loadMoreError: loadMoreError)
}

func resolveReplyMeResetState() -> ReplyMeFeedStateSpec {
    ReplyMeFeedStateSpec(isLoading: true, isRefreshing: false, isLoadingMore: false, itemCount: 0, cursor: nil, cursorTime: nil, hasMore: false, errorMessage: nil, operationBusy: false, loadMoreError: nil)
}

func resolveReplyMeErrorText(message: String?, isRefresh: Bool) -> String {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if !trimmed.isEmpty { return trimmed }
    return isRefresh ? "刷新失败" : "加载失败"
}