import Foundation

/// 上游 following/FansListViewModel.kt 的 Swift 对照：粉丝列表状态（账号身份隔离、分页加载与更多、错误、总数、移除后计数与列表同步更新）。
struct FansListState: Equatable {
    var accountMid: Int64
    var users: [String] = []
    var total: Int? = nil
    var loading: Bool = false
    var loadingMore: Bool = false
    var hasMore: Bool = true
    var error: String? = nil
    var page: Int = 1
}

func resolveFansListRefresh(_ state: inout FansListState, accountMid: Int64) -> FansListState {
    state = FansListState(accountMid: accountMid, users: [], total: nil, loading: true, loadingMore: false, hasMore: true, error: nil, page: 1)
    return state
}

func resolveFansListPageLoaded(_ state: inout FansListState, page: Int, users: [String], total: Int, hasMore: Bool, append: Bool) -> FansListState {
    state.users = append ? state.users + users : users
    state.total = max(total, 0)
    state.page = max(page, 1)
    state.hasMore = hasMore
    state.loading = false
    state.loadingMore = false
    state.error = nil
    return state
}

func resolveFansListAfterRemoval(_ state: inout FansListState, removedUser: String) -> FansListState {
    state.users.removeAll { $0 == removedUser }
    if let total = state.total { state.total = max(total - 1, 0) }
    return state
}

func shouldLoadMoreFansList(_ state: FansListState) -> Bool { state.hasMore && !state.loading && !state.loadingMore }