import Foundation

/// 上游 live/LiveSearchResults.kt 的 Swift 对照：直播搜索结果状态（去重合并、总数/下一页/是否还有更多与错误分流）。
struct LiveSearchResultsState<Item: Equatable>: Equatable {
    var items: [Item] = []
    var total: Int? = nil
    var nextPage: Int = 1
    var hasMore: Bool = false
    var loading: Bool = false
    var loadingMore: Bool = false
    var error: String? = nil
    var moreError: String? = nil
}

func shouldStartLiveSearch(reset: Bool, hasMore: Bool, loading: Bool, loadingMore: Bool, keyword: String) -> Bool {
    if keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    if reset { return true }
    return hasMore && !loading && !loadingMore
}

func beginLiveSearchLoad<Item: Equatable>(state: inout LiveSearchResultsState<Item>, reset: Bool) {
    state.loading = reset
    state.loadingMore = !reset
    state.error = nil
    state.moreError = nil
}

func applyLiveSearchSuccess<Item: Equatable>(state: inout LiveSearchResultsState<Item>, page: Int, newItems: [Item], count: Int?, reset: Bool, pageSize: Int, itemKey: (Item) -> Int64) {
    let previousSize = state.items.count
    let combined = reset ? newItems : state.items + newItems
    var seen: Set<Int64> = []
    var deduped: [Item] = []
    for item in combined {
        if seen.insert(itemKey(item)).inserted { deduped.append(item) }
    }
    state.items = deduped
    if reset || count != nil { state.total = count }
    state.nextPage = page + 1
    let moreByCount: Bool
    if let total = state.total {
        moreByCount = state.items.count < total
    } else {
        moreByCount = newItems.count == max(pageSize, 1)
    }
    state.hasMore = !newItems.isEmpty && (reset || state.items.count > previousSize) && moreByCount
    state.loading = false
    state.loadingMore = false
}

func applyLiveSearchFailure<Item: Equatable>(state: inout LiveSearchResultsState<Item>, reset: Bool, message: String) {
    if reset { state.error = message } else { state.moreError = message }
    state.loading = false
    state.loadingMore = false
}

func clearLiveSearchResults<Item: Equatable>(_ state: inout LiveSearchResultsState<Item>) {
    state = LiveSearchResultsState<Item>()
}