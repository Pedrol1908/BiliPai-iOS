import Foundation

/// 上游 LiveAreaScreenPolicy.kt 的 Swift 对照：直播分区子项排序、收藏标签与父分区 Tab 宽度。
struct LiveAreaPolicyChild: Equatable { let id: String; let parentId: String; let name: String; let pic: String; let parentName: String; let hotStatus: Int }
struct LiveAreaPolicyParent: Equatable { let id: Int; let name: String }
struct LiveFavoriteTagEntry: Equatable { let parentAreaId: Int; let areaId: Int; let title: String; let coverUrl: String; let parentTitle: String }

enum LiveAreaScreenPolicy {
    static let favoriteTagLimit = Int.max

    static func sortChildrenForDisplay(_ children: [LiveAreaPolicyChild]) -> [LiveAreaPolicyChild] {
        children.enumerated().sorted { lhs, rhs in
            let lHot = lhs.element.hotStatus == 1 ? 0 : 1
            let rHot = rhs.element.hotStatus == 1 ? 0 : 1
            if lHot != rHot { return lHot < rHot }
            return lhs.offset < rhs.offset
        }.map { $0.element }
    }

    static func toFavoriteTagEntry(child: LiveAreaPolicyChild, parentArea: LiveAreaPolicyParent) -> LiveFavoriteTagEntry {
        let areaId = Int(child.id) ?? 0
        let parentId = Int(child.parentId) ?? parentArea.id
        let parentName = child.parentName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? parentArea.name : child.parentName
        return LiveFavoriteTagEntry(parentAreaId: parentId, areaId: areaId, title: child.name, coverUrl: child.pic, parentTitle: parentName)
    }

    static func toggleFavoriteTag(current: [LiveFavoriteTagEntry], entry: LiveFavoriteTagEntry, maxSize: Int = favoriteTagLimit) -> [LiveFavoriteTagEntry] {
        let without = current.filter { !($0.parentAreaId == entry.parentAreaId && $0.areaId == entry.areaId) }
        if without.count != current.count { return without }
        return Array((without + [entry]).suffix(max(maxSize, 1)))
    }

    static func resolveParentTabItemWidthDp(containerWidthDp: Float, itemCount: Int, maxVisibleItems: Int = 4, minScrollableItemWidthDp: Float = 112) -> Float {
        if containerWidthDp <= 0 || itemCount <= 0 { return 0 }
        let visibleCount = max(min(itemCount, maxVisibleItems), 1)
        let fitted = containerWidthDp / Float(visibleCount)
        return itemCount > maxVisibleItems ? max(fitted, minScrollableItemWidthDp) : fitted
    }

    static func shouldUseParentLiquidIndicator(itemCount: Int, bottomBarLiquidGlassEnabled: Bool) -> Bool {
        itemCount > 1 && bottomBarLiquidGlassEnabled
    }
}