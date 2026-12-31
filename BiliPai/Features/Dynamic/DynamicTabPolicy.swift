import Foundation

/// 上游 DynamicTabPolicy.kt 的 Swift 对照：动态页签规格、可见性/排序、选中页与指示器位置。
struct DynamicTabSpec: Equatable, Identifiable {
    let id: String
    let title: String
    let logicalIndex: Int
    func localizedTitle() -> String { title }
}

struct DynamicPagerInvalidPageKey: Equatable {
    let page: Int
}

enum DynamicPagerTabKey: Equatable {
    case logical(Int)
    case invalid(Int)
}

enum DynamicTabReselectAction: Equatable {
    case switchTab
    case scrollToTop
}

let allDynamicTabSpecs: [DynamicTabSpec] = [
    DynamicTabSpec(id: "all", title: "全部", logicalIndex: 0),
    DynamicTabSpec(id: "video", title: "投稿", logicalIndex: 1),
    DynamicTabSpec(id: "pgc", title: "番剧", logicalIndex: 2),
    DynamicTabSpec(id: "article", title: "专栏", logicalIndex: 3)
]

let defaultDynamicTabVisibleIds: Set<String> = Set(allDynamicTabSpecs.map { $0.id })

enum DynamicTabPolicy {
    static func resolveDynamicVisibleTabs(visibleTabIds: Set<String>, tabOrder: [String] = []) -> [DynamicTabSpec] {
        let visible = allDynamicTabSpecs
            .filter { visibleTabIds.contains($0.id) }
            .sorted { lhs, rhs in
                let l = tabOrder.firstIndex(of: lhs.id) ?? tabOrder.count
                let r = tabOrder.firstIndex(of: rhs.id) ?? tabOrder.count
                if l != r { return l < r }
                return lhs.logicalIndex < rhs.logicalIndex
            }
        return visible.isEmpty ? [allDynamicTabSpecs[0]] : visible
    }

    static func resolveDynamicSelectedTabWithinVisibleTabs(selectedTab: Int, visibleTabs: [DynamicTabSpec]) -> Int {
        if visibleTabs.isEmpty { return 0 }
        if let match = visibleTabs.first(where: { $0.logicalIndex == selectedTab }) { return match.logicalIndex }
        return visibleTabs[0].logicalIndex
    }

    static func resolveDynamicSelectedVisibleTabIndex(selectedTab: Int, visibleTabs: [DynamicTabSpec]) -> Int {
        if visibleTabs.isEmpty { return 0 }
        let index = visibleTabs.firstIndex(where: { $0.logicalIndex == selectedTab })
        return index ?? 0
    }

    static func resolveDynamicVisibleTabIdsAfterToggle(currentVisibleTabIds: Set<String>, targetTabId: String) -> Set<String> {
        let validIds = Set(allDynamicTabSpecs.map { $0.id })
        let filtered = currentVisibleTabIds.filter { validIds.contains($0) }
        let normalized = filtered.isEmpty ? defaultDynamicTabVisibleIds : filtered
        if normalized.contains(targetTabId) {
            if normalized.count <= 1 { return normalized }
            return normalized.subtracting([targetTabId])
        }
        return normalized.union([targetTabId])
    }

    static func shouldAllowDynamicTabVisibilityToggleOff(currentVisibleTabIds: Set<String>, targetTabId: String) -> Bool {
        !(currentVisibleTabIds.contains(targetTabId) && currentVisibleTabIds.count <= 1)
    }

    static func resolveDynamicSettledLogicalTab(settledPage: Int, visibleTabs: [DynamicTabSpec]) -> Int? {
        visibleTabs.indices.contains(settledPage) ? visibleTabs[settledPage].logicalIndex : nil
    }

    static func resolveDynamicPagerTabKey(visibleTabs: [DynamicTabSpec], page: Int) -> DynamicPagerTabKey {
        if visibleTabs.indices.contains(page) { return .logical(visibleTabs[page].logicalIndex) }
        return .invalid(page)
    }

    static func resolveDynamicPagerIndicatorPosition(currentPage: Int, currentPageOffsetFraction: Float, pageCount: Int) -> Float {
        if pageCount <= 0 { return 0 }
        let position = Float(currentPage) + currentPageOffsetFraction
        return min(max(position, 0), Float(pageCount - 1))
    }

    static func resolveDynamicTabReselectAction(currentVisibleIndex: Int, tappedVisibleIndex: Int) -> DynamicTabReselectAction {
        currentVisibleIndex == tappedVisibleIndex ? .scrollToTop : .switchTab
    }
}