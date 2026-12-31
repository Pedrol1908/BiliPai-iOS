import Foundation

/// 上游 HomeLiveTabRoutingPolicy.kt 的 Swift 对照：首页顶栏直播/追番嵌入页、返回目标与滚动目标。
enum HomeCategoryKind: Equatable { case recommend, anime, live, other }
enum HomeTopTabEntry: Equatable { case partition, subscriptions, category(HomeCategoryKind) }
enum HomeTopTabScrollTarget: Equatable { case feed, live, bangumi, partition, subscription }

enum HomeLiveTabRoutingPolicy {
    static func shouldOpenLiveListFromHomeTopTab(category: HomeCategoryKind) -> Bool { false }
    static func shouldOpenBangumiFromHomeTopTab(category: HomeCategoryKind) -> Bool { false }
    static func shouldEmbedLivePageInHomeTopTab(category: HomeCategoryKind) -> Bool { category == .live }
    static func shouldEmbedBangumiPageInHomeTopTab(category: HomeCategoryKind) -> Bool { category == .anime }

    static func resolveHomeLiveTabBackTargetPage(entries: [HomeTopTabEntry], currentPage: Int, isTopLevelActive: Bool) -> Int? {
        guard isTopLevelActive, entries.indices.contains(currentPage), case .category(let category) = entries[currentPage], shouldEmbedLivePageInHomeTopTab(category: category) else { return nil }
        if let recommendIndex = entries.firstIndex(where: { if case .category(.recommend) = $0 { return true }; return false }) { return recommendIndex }
        return entries.firstIndex(where: { $0 != entries[currentPage] })
    }

    static func resolveHomeTopTabScrollTarget(entry: HomeTopTabEntry?) -> HomeTopTabScrollTarget {
        switch entry {
        case .partition: return .partition
        case .subscriptions: return .subscription
        case .category(let category):
            if shouldEmbedLivePageInHomeTopTab(category: category) { return .live }
            if shouldEmbedBangumiPageInHomeTopTab(category: category) { return .bangumi }
            return .feed
        case nil: return .feed
        }
    }
}