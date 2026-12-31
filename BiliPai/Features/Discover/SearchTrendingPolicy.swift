import Foundation

/// 上游 search/SearchTrendingViewModel.kt 的 Swift 对照：热搜刷新状态（首屏 loading / 已有内容 refreshing、成功写入与失败文案）。
struct SearchTrendingState<Item: Equatable>: Equatable {
    var isLoading: Bool = true
    var isRefreshing: Bool = false
    var items: [Item] = []
    var pinnedCount: Int = 0
    var error: String? = nil
}

func beginSearchTrendingRefresh<Item: Equatable>(_ state: inout SearchTrendingState<Item>) {
    let showInitialLoading = state.items.isEmpty
    state.isLoading = showInitialLoading
    state.isRefreshing = !showInitialLoading
    state.error = nil
}

func applySearchTrendingSuccess<Item: Equatable>(_ state: inout SearchTrendingState<Item>, items: [Item], pinnedCount: Int) {
    state.isLoading = false
    state.isRefreshing = false
    state.items = items
    state.pinnedCount = pinnedCount
}

func resolveSearchTrendingFailureMessage(_ message: String?) -> String {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "热搜加载失败" : trimmed
}

func applySearchTrendingFailure<Item: Equatable>(_ state: inout SearchTrendingState<Item>, message: String?) {
    state.isLoading = false
    state.isRefreshing = false
    state.error = resolveSearchTrendingFailureMessage(message)
}