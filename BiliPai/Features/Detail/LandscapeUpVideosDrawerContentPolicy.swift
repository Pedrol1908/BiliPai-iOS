import Foundation

/// 上游 video/ui/section/LandscapeUpVideosDrawerContent.kt 的 Swift 对照：横屏 UP 主投稿抽屉（分页加载、当前播放高亮、滚动定位、加载更多与空态）。
struct LandscapeUpVideosDrawerContentSpec: Equatable {
    var mid: Int64
    var items: [String]
    var page: Int
    var hasMore: Bool
    var isLoading: Bool
    var isLoadingMore: Bool
    var error: String?
    var currentPlayingIndex: Int?
    var showsEmptyState: Bool
}

func resolveLandscapeUpVideosDrawerContentSpec(mid: Int64, items: [String], page: Int, hasMore: Bool, isLoading: Bool, isLoadingMore: Bool, error: String?, currentBvid: String?) -> LandscapeUpVideosDrawerContentSpec {
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let playingIndex = currentBvid.flatMap { items.firstIndex(of: $0) }
    return LandscapeUpVideosDrawerContentSpec(mid: mid, items: items, page: max(page, 1), hasMore: hasMore, isLoading: isLoading, isLoadingMore: isLoadingMore, error: trimmed.isEmpty ? nil : trimmed, currentPlayingIndex: playingIndex, showsEmptyState: !isLoading && trimmed.isEmpty && items.isEmpty)
}

func shouldLoadMoreLandscapeUpVideos(state: LandscapeUpVideosDrawerContentSpec) -> Bool { state.hasMore && !state.isLoading && !state.isLoadingMore }