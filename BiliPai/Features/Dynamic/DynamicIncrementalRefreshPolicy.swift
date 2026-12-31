import Foundation

/// 上游 DynamicIncrementalRefreshPolicy.kt 的 Swift 对照：增量刷新重叠检测、边界与刷新条件。
let FOLLOWINGS_REFRESH_TTL_MS: Int64 = 5 * 60 * 1000

struct IncrementalRefreshBoundary: Equatable {
    let boundaryKey: String?
    let prependedCount: Int
}

enum DynamicIncrementalRefreshPolicy {
    static func dynamicFeedItemKey(_ item: DynamicItem) -> String {
        if !item.id_str.isEmpty { return item.id_str }
        let authorMid = item.modules.module_author?.mid ?? 0
        let pubTs = item.modules.module_author?.pub_ts ?? 0
        return String(item.type) + "-" + String(authorMid) + "-" + String(pubTs)
    }

    static func dynamicTimelineItemsOverlap(existing: [DynamicItem], incoming: [DynamicItem]) -> Bool {
        if existing.isEmpty || incoming.isEmpty { return false }
        let existingKeys = Set(existing.map(dynamicFeedItemKey))
        return incoming.contains { existingKeys.contains(dynamicFeedItemKey($0)) }
    }

    static func canPerformIncrementalTimelineRefresh(isRefresh: Bool, incrementalRefreshEnabled: Bool, isCachePlaceholder: Bool = false, existingItems: [DynamicItem], incomingItems: [DynamicItem]) -> Bool {
        if !isRefresh || !incrementalRefreshEnabled { return false }
        if isCachePlaceholder { return false }
        if existingItems.isEmpty || incomingItems.isEmpty { return false }
        return dynamicTimelineItemsOverlap(existing: existingItems, incoming: incomingItems)
    }

    static func resolveIncrementalRefreshBoundary(existingKeys: [String], mergedKeys: [String]) -> IncrementalRefreshBoundary {
        guard let first = existingKeys.first, mergedKeys.contains(first) else {
            return IncrementalRefreshBoundary(boundaryKey: nil, prependedCount: 0)
        }
        let dividerIndex = mergedKeys.firstIndex(of: first) ?? 0
        return IncrementalRefreshBoundary(boundaryKey: first, prependedCount: max(0, dividerIndex))
    }

    static func resolveOldContentDividerIndex(displayKeys: [String], boundaryKey: String?, showDivider: Bool) -> Int {
        guard showDivider, let key = boundaryKey, !key.isEmpty, let index = displayKeys.firstIndex(of: key), index > 0 else { return -1 }
        return index
    }

    static func resolveDynamicRefreshDividerGridIndex(dividerDataIndex: Int, leadingGridItemCount: Int = 1) -> Int {
        if dividerDataIndex < 0 { return -1 }
        return dividerDataIndex + max(0, leadingGridItemCount)
    }

    static func shouldReloadFollowings(nowMs: Int64, lastLoadMs: Int64, ttlMs: Int64 = FOLLOWINGS_REFRESH_TTL_MS) -> Bool {
        if lastLoadMs <= 0 { return true }
        return nowMs - lastLoadMs >= ttlMs
    }

    static func shouldStartDynamicRefresh(isRefreshing: Bool, isLoadingLocked: Bool) -> Bool {
        !isRefreshing && !isLoadingLocked
    }

    /// 上游 shouldUseSelectedUserDynamicFeed：仅全部/投稿/专栏三个逻辑页签支持按 UP 过滤。
    static func shouldUseSelectedUserDynamicFeed(selectedTab: Int, selectedUserId: Int64?) -> Bool {
        selectedUserId != nil && (selectedTab == 0 || selectedTab == 1 || selectedTab == 3)
    }

    static func resolveDynamicRefreshUserId(selectedTab: Int, selectedUserId: Int64?) -> Int64? {
        shouldUseSelectedUserDynamicFeed(selectedTab: selectedTab, selectedUserId: selectedUserId) ? selectedUserId : nil
    }
}