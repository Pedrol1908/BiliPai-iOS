import Foundation

/// 上游 SearchContentStatePolicy.kt 的 Swift 对照：搜索结果正文/页脚/落地分区状态与加载更多条件。
enum SearchResultBodyMode: Equatable { case loading, error, empty, content }
enum SearchResultFooterMode: Equatable { case none, loading, error, end }
enum SearchLandingSectionMode: Equatable { case hidden, loading, error, content, empty }
struct SearchResultPresentation: Equatable { let body: SearchResultBodyMode; let footer: SearchResultFooterMode }

enum SearchContentStatePolicy {
    static func shouldLoadMoreSearchVideos(itemCount: Int, lastVisibleItemIndex: Int, hasMoreResults: Bool, isSearching: Bool, isLoadingMore: Bool, hasError: Bool) -> Bool {
        hasMoreResults && !isSearching && !isLoadingMore && !hasError && (itemCount == 0 || lastVisibleItemIndex >= max(itemCount - 3, 0))
    }

    static func resolveSearchResultPresentation(itemCount: Int, isSearching: Bool, error: String?, emptyStateReason: SearchEmptyStateReason, isLoadingMore: Bool, loadMoreError: String?, hasMoreResults: Bool) -> SearchResultPresentation {
        let body: SearchResultBodyMode
        if isSearching && itemCount == 0 { body = .loading }
        else if error != nil && itemCount == 0 { body = .error }
        else if emptyStateReason != .none && itemCount == 0 { body = .empty }
        else { body = .content }
        let footer: SearchResultFooterMode
        if itemCount == 0 || body != .content { footer = .none }
        else if isLoadingMore { footer = .loading }
        else if loadMoreError != nil { footer = .error }
        else if !hasMoreResults { footer = .end }
        else { footer = .none }
        return SearchResultPresentation(body: body, footer: footer)
    }

    static func resolveSearchLandingSectionMode(enabled: Bool, itemCount: Int, isRefreshing: Bool, error: String?) -> SearchLandingSectionMode {
        if !enabled { return .hidden }
        if isRefreshing && itemCount == 0 { return .loading }
        if error != nil && itemCount == 0 { return .error }
        if itemCount == 0 { return .empty }
        return .content
    }

    static func shouldRecordSearchHistory(recordingEnabled: Bool, globalPrivacyMode: Bool) -> Bool {
        recordingEnabled && !globalPrivacyMode
    }
}