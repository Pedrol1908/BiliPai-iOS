import Foundation

/// 上游 SubscriptionFeedFilterPolicy.kt 的 Swift 对照：订阅分组摘要/分类 chip/同步后选中分组/未读计数与筛选。
enum SubscriptionFeedCollectionFilter: Equatable {
    case all, unread, readLater, favorites
}

struct SubscriptionFeedFilterCounts: Equatable {
    let totalUnread: Int
    let readLaterCount: Int
    let favoritesCount: Int
    let unreadBySource: [String: Int]
    let unreadByGroup: [String: Int]
}

struct SubscriptionCategoryChipItem: Equatable {
    let group: String?
    let unreadCount: Int
    let sourceCount: Int
}

struct SubscriptionGroupSummary: Equatable {
    let group: String
    let totalCount: Int
    let enabledCount: Int
    var allEnabled: Bool { totalCount > 0 && enabledCount == totalCount }
}

struct SavedSubscriptionFeed: Equatable {
    var group: String = ""
    var enabled: Bool = true
}

struct FeedSourceItem: Equatable {
    var id: String = ""
    var group: String = ""
}

struct ParsedFeedItem: Equatable {
    var sourceId: String = ""
    var key: String = ""
}

struct SavedArticleBookmark: Equatable {
    var isReadLater: Bool = false
    var isFavorite: Bool = false
}

enum SubscriptionFeedFilterPolicy {
    private static func resolveOrderedSubscriptionCategories(feedGroups: [String], savedCategories: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for raw in savedCategories {
            let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty && seen.insert(name).inserted { result.append(name) }
        }
        for raw in feedGroups {
            let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty && seen.insert(name).inserted { result.append(name) }
        }
        return result
    }

    static func computeSubscriptionGroupSummaries(feeds: [SavedSubscriptionFeed], savedCategories: [String] = []) -> [SubscriptionGroupSummary] {
        if feeds.isEmpty && savedCategories.isEmpty { return [] }
        var grouped: [String: [SavedSubscriptionFeed]] = [:]
        for feed in feeds { grouped[feed.group.trimmingCharacters(in: .whitespacesAndNewlines), default: []].append(feed) }
        let orderedNames = resolveOrderedSubscriptionCategories(feedGroups: Array(grouped.keys), savedCategories: savedCategories)
        var result: [SubscriptionGroupSummary] = []
        for name in orderedNames {
            let groupFeeds = grouped[name] ?? []
            result.append(SubscriptionGroupSummary(group: name, totalCount: groupFeeds.count, enabledCount: groupFeeds.filter { $0.enabled }.count))
        }
        let ungrouped = grouped[""] ?? []
        if !ungrouped.isEmpty {
            result.append(SubscriptionGroupSummary(group: "", totalCount: ungrouped.count, enabledCount: ungrouped.filter { $0.enabled }.count))
        }
        return result
    }

    static func buildSubscriptionCategoryChipItems(sources: [FeedSourceItem], savedCategories: [String], unreadByGroup: [String: Int], totalUnread: Int) -> [SubscriptionCategoryChipItem] {
        let orderedNames = resolveOrderedSubscriptionCategories(feedGroups: sources.map { $0.group }, savedCategories: savedCategories)
        if orderedNames.isEmpty { return [] }
        var sourceCountByGroup: [String: Int] = [:]
        for source in sources { sourceCountByGroup[source.group.trimmingCharacters(in: .whitespacesAndNewlines), default: 0] += 1 }
        let ungroupedCount = sourceCountByGroup[""] ?? 0
        var result: [SubscriptionCategoryChipItem] = [SubscriptionCategoryChipItem(group: nil, unreadCount: totalUnread, sourceCount: sources.count)]
        for name in orderedNames {
            result.append(SubscriptionCategoryChipItem(group: name, unreadCount: unreadByGroup[name] ?? 0, sourceCount: sourceCountByGroup[name] ?? 0))
        }
        if ungroupedCount > 0 {
            result.append(SubscriptionCategoryChipItem(group: "", unreadCount: unreadByGroup[""] ?? 0, sourceCount: ungroupedCount))
        }
        return result
    }

    static func resolveSelectedGroupAfterSync(currentSelectedGroup: String?, sources: [FeedSourceItem], savedCategories: [String]) -> String? {
        guard let active = currentSelectedGroup else { return nil }
        let orderedNames = resolveOrderedSubscriptionCategories(feedGroups: sources.map { $0.group }, savedCategories: savedCategories)
        if active.isEmpty {
            let hasUngrouped = sources.contains(where: { $0.group.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
            return (!orderedNames.isEmpty && hasUngrouped) ? "" : nil
        }
        return orderedNames.contains(active) ? active : nil
    }

    static func computeSubscriptionUnreadCounts(sources: [FeedSourceItem], items: [ParsedFeedItem], readKeys: Set<String>, bookmarks: [SavedArticleBookmark] = []) -> SubscriptionFeedFilterCounts {
        var groupBySource: [String: String] = [:]
        for source in sources { groupBySource[source.id] = source.group }
        var unreadBySource: [String: Int] = [:]
        var unreadByGroup: [String: Int] = [:]
        var totalUnread = 0
        for item in items where !readKeys.contains(item.key) {
            totalUnread += 1
            unreadBySource[item.sourceId, default: 0] += 1
            let group = groupBySource[item.sourceId] ?? ""
            unreadByGroup[group, default: 0] += 1
        }
        return SubscriptionFeedFilterCounts(totalUnread: totalUnread, readLaterCount: bookmarks.filter { $0.isReadLater }.count, favoritesCount: bookmarks.filter { $0.isFavorite }.count, unreadBySource: unreadBySource, unreadByGroup: unreadByGroup)
    }
}