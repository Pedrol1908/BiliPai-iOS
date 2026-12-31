import Foundation

/// 上游 VideoCommentPerformancePolicy.kt 的 Swift 对照：评论预加载阈值与播放/滚动时轻量渲染。
enum VideoCommentPerformancePolicy {
    static func shouldLoadMoreVideoComments(lastVisibleItemIndex: Int, totalItemsCount: Int, isLoading: Bool, isEnd: Bool, prefetchThreshold: Int = 3) -> Bool {
        if isLoading || isEnd { return false }
        if totalItemsCount <= 0 || lastVisibleItemIndex < 0 { return false }
        return lastVisibleItemIndex >= totalItemsCount - 1 - prefetchThreshold
    }

    static func shouldUseLightweightCommentRendering(selectedTabIndex: Int, isVideoPlaying: Bool, isCommentListScrolling: Bool = false) -> Bool {
        if selectedTabIndex != 1 { return false }
        return isVideoPlaying || isCommentListScrolling
    }
}