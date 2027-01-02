import Foundation

/// 上游 space/SpaceMemberGuardViewModel.kt 的 Swift 对照：UP 主大航海（舰队）列表状态（刷新重置分页与取消旧任务、顶部领奖台取前三、加载更多门控、失败文案）。
struct SpaceMemberGuardState: Equatable {
    var upName: String
    var totalCount: Int64 = 0
    var isLoading: Bool = true
    var isLoadingMore: Bool = false
    var error: String? = nil
    var items: [String] = []
    var tops: [String] = []
    var hasMore: Bool = false
    var page: Int = 1
}

func resolveSpaceMemberGuardRefresh(_ state: inout SpaceMemberGuardState, upName: String, initialCount: Int64) -> Int {
    state.upName = upName
    state.totalCount = max(initialCount, 0)
    state.isLoading = true
    state.isLoadingMore = false
    state.error = nil
    state.items = []
    state.tops = []
    state.hasMore = false
    state.page = 1
    return state.page
}

func resolveSpaceMemberGuardPageLoaded(_ state: inout SpaceMemberGuardState, page: Int, items: [String], total: Int64, hasMore: Bool) -> Bool {
    if page <= 1 { state.items = items } else { state.items.append(contentsOf: items) }
    state.tops = Array(items.prefix(3))
    state.totalCount = max(total, 0)
    state.hasMore = hasMore
    state.page = page
    state.isLoading = false
    state.isLoadingMore = false
    state.error = nil
    return true
}

func shouldLoadMoreSpaceMemberGuard(_ state: SpaceMemberGuardState) -> Bool {
    state.hasMore && !state.isLoading && !state.isLoadingMore
}

func resolveSpaceMemberGuardError(_ state: inout SpaceMemberGuardState, message: String?) {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    state.error = trimmed.isEmpty ? "加载失败，请重试" : trimmed
    state.isLoading = false
    state.isLoadingMore = false
}