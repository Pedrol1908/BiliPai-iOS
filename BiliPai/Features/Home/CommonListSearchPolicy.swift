import Foundation

/// 上游 CommonListSearchPolicy.kt 的 Swift 对照：通用列表视频按标题/UP 主搜索与空结果继续加载。
enum CommonListSearchPolicy {
    static func filterCommonListVideosByQuery(items: [FeedItem], query: String) -> [FeedItem] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return items }
        return items.filter { item in
            (item.title ?? "").localizedCaseInsensitiveContains(normalized) || (item.owner?.name ?? "").localizedCaseInsensitiveContains(normalized)
        }
    }

    static func shouldLoadMoreCommonListSearchResults(searchQuery: String, filteredItemCount: Int, hasMore: Bool, isLoadingMore: Bool) -> Bool {
        !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && filteredItemCount == 0 && hasMore && !isLoadingMore
    }
}