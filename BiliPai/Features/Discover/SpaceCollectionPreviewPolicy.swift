import Foundation

/// 上游 space/SpaceCollectionPreview.kt 的 Swift 对照：合集预览仅对可见项触发回调；季度归档迟到短结果不覆盖已加载较长列表，空结果也算已加载。
enum SpaceCollectionKind: String, Equatable { case season, series }

struct SpaceCollectionPreviewKey: Hashable {
    var kind: SpaceCollectionKind
    var id: Int
}

struct SpaceSeasonArchiveItem: Equatable {
    var id: Int
    var title: String
}

/// 仅当条目与视口有交集时可见。
func isSpaceCollectionPreviewItemVisible(itemTop: Float, itemHeight: Float, viewportStart: Float, viewportEnd: Float) -> Bool {
    let height = max(itemHeight, 0)
    return itemTop < viewportEnd && itemTop + height > viewportStart
}

/// 从可见条目键中筛出预览目标，保持顺序并去重。
func resolveVisibleSpaceCollectionPreviewTargets(visibleKeys: [SpaceCollectionPreviewKey], targets: [SpaceCollectionPreviewKey: String]) -> [(SpaceCollectionPreviewKey, String)] {
    var seen = Set<SpaceCollectionPreviewKey>()
    var result: [(SpaceCollectionPreviewKey, String)] = []
    for key in visibleKeys where seen.insert(key).inserted {
        if let target = targets[key] { result.append((key, target)) }
    }
    return result
}

/// 已加载较长列表不能被迟到的较短结果覆盖；首次加载（含空结果）记为已加载。
func applySpaceSeasonArchives(existing: [SpaceSeasonArchiveItem], incoming: [SpaceSeasonArchiveItem], alreadyLoaded: Bool) -> (items: [SpaceSeasonArchiveItem], loaded: Bool) {
    if !alreadyLoaded { return (incoming, true) }
    if incoming.count < existing.count { return (existing, true) }
    return (incoming, true)
}

func shouldObserveSpaceCollectionPreviews(active: Bool, targetCount: Int) -> Bool { active && targetCount > 0 }