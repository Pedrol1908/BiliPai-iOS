import Foundation

/// 上游 search/TopicDetailViewModel.kt 的 Swift 对照：话题详情状态（详情/条目/偏移/是否更多/排序切换/发布中与错误；切换排序重置偏移并重载）。
struct TopicDetailState: Equatable {
    var isLoading: Bool = false
    var isSwitchingSort: Bool = false
    var isLoadingMore: Bool = false
    var detailsTitle: String? = nil
    var items: [String] = []
    var offset: String = ""
    var hasMore: Bool = false
    var sortOptions: [Int] = []
    var selectedSortBy: Int = 0
    var isPublishing: Bool = false
    var publishError: String? = nil
    var error: String? = nil
}

func resolveTopicDetailAfterSortSwitch(_ state: inout TopicDetailState, sortBy: Int) -> TopicDetailState {
    state.selectedSortBy = sortBy
    state.isSwitchingSort = true
    state.offset = ""
    state.items = []
    state.hasMore = false
    state.error = nil
    return state
}

func resolveTopicDetailPageLoaded(_ state: inout TopicDetailState, detailsTitle: String?, items: [String], offset: String, hasMore: Bool, append: Bool) -> TopicDetailState {
    if let detailsTitle = detailsTitle { state.detailsTitle = detailsTitle }
    state.items = append ? state.items + items : items
    state.offset = offset
    state.hasMore = hasMore
    state.isLoading = false
    state.isSwitchingSort = false
    state.isLoadingMore = false
    state.error = nil
    return state
}

func resolveTopicDetailPublishOutcome(_ state: inout TopicDetailState, succeeded: Bool, errorMessage: String?) -> TopicDetailState {
    state.isPublishing = false
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    state.publishError = succeeded ? nil : (trimmed.isEmpty ? "发布失败" : trimmed)
    return state
}

func shouldLoadMoreTopicDetail(_ state: TopicDetailState) -> Bool { state.hasMore && !state.isLoading && !state.isLoadingMore }