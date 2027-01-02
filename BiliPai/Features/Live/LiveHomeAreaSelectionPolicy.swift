import Foundation

/// 上游 LiveHomeAreaSelectionPolicy.kt 的 Swift 对照：直播首页推荐/关注/分区索引映射与房间查询参数。
struct LiveFeedAreaEntry: Equatable { let title: String; let areaId: Int; let parentAreaId: Int }
struct LiveAreaRoomQuery: Equatable { let parentAreaId: Int; let areaId: Int }

enum LiveHomeAreaSelectionPolicy {
    static let recommendIndex = 0
    static let followedIndex = 1
    static let areaIndexOffset = 2

    static func isLiveHomeFollowedTab(selectedAreaIndex: Int) -> Bool { selectedAreaIndex == followedIndex }
    static func resolveLiveHomeAreaListIndex(selectedAreaIndex: Int) -> Int { selectedAreaIndex - areaIndexOffset }
    static func resolveLiveHomeSelectedIndexForArea(areaListIndex: Int) -> Int { areaListIndex + areaIndexOffset }

    static func resolveLiveHomeAreaEntries(feedEntries: [LiveFeedAreaEntry], areaParents: [LiveAreaParent]) -> [LiveFeedAreaEntry] {
        if !feedEntries.isEmpty { return feedEntries }
        return areaParents.map { LiveFeedAreaEntry(title: $0.name ?? "", areaId: 0, parentAreaId: $0.id) }
    }

    static func resolveLiveAreaRoomQuery(parentAreaId: Int, areaId: Int) -> LiveAreaRoomQuery? {
        let resolvedParent = parentAreaId > 0 ? parentAreaId : (areaId > 0 ? areaId : 0)
        guard resolvedParent > 0 else { return nil }
        return LiveAreaRoomQuery(parentAreaId: resolvedParent, areaId: parentAreaId > 0 ? max(areaId, 0) : 0)
    }

    static func resolveRefreshedLiveHomeAreaIndex(selectedIndex: Int, parentAreaId: Int, areaId: Int, entries: [LiveFeedAreaEntry]) -> Int {
        if selectedIndex == recommendIndex || selectedIndex == followedIndex { return selectedIndex }
        guard let index = entries.firstIndex(where: { $0.parentAreaId == parentAreaId && $0.areaId == areaId }) else { return -1 }
        return resolveLiveHomeSelectedIndexForArea(areaListIndex: index)
    }
}