import Foundation

/// 上游 space/SpaceWebVideosViewModel.kt 的 Swift 对照：空间网页投稿列表状态（每页 30 条、总页数与是否有更多、标签/排序、加载与错误、列表修订号）。
let SPACE_WEB_PAGE_SIZE = 30

struct SpaceWebVideosState: Equatable {
    var items: [String] = []
    var count: Int? = nil
    var page: Int = 1
    var tag: String = "全部类型"
    var order: String = "pubdate"
    var isLoading: Bool = false
    var error: String? = nil
    var listRevision: Int = 0

    var totalPages: Int? {
        guard let count = count else { return nil }
        return (max(count, 0) + SPACE_WEB_PAGE_SIZE - 1) / SPACE_WEB_PAGE_SIZE
    }
    var hasMore: Bool {
        guard let totalPages = totalPages else { return false }
        return page < totalPages
    }
}

func resolveSpaceWebVideosPageLoaded(_ state: inout SpaceWebVideosState, page: Int, count: Int, items: [String], append: Bool) -> SpaceWebVideosState {
    state.count = max(count, 0)
    state.page = max(page, 1)
    state.items = append ? state.items + items : items
    state.listRevision += 1
    state.isLoading = false
    state.error = nil
    return state
}

func resolveSpaceWebVideosError(_ state: inout SpaceWebVideosState, message: String?) {
    state.isLoading = false
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    state.error = trimmed.isEmpty ? "加载失败" : trimmed
}