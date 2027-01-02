import Foundation

/// 上游 video/ui/components/CollectionAccessBadge.kt 的 Swift 对照：条目权限角标只按当前条目补全，失败保留已有标签，不给整个合集推断权限。
struct CollectionAccessEpisodeInput: Equatable {
    var bvid: String = ""
    var aid: Int64 = 0
    var accessLabel: String? = nil
}

/// 先用已知详情，再退回缓存；均缺失返回 nil（等待当前条目异步补全）。
func resolveCollectionEpisodeAccessSeed(episode: CollectionAccessEpisodeInput, knownDetail: CollectionAccessEpisodeInput?, cachedDetail: CollectionAccessEpisodeInput?) -> String? {
    func resolve(_ detail: CollectionAccessEpisodeInput?) -> String? {
        guard let label = detail?.accessLabel?.trimmingCharacters(in: .whitespacesAndNewlines), !label.isEmpty else { return nil }
        return label
    }
    return resolve(knownDetail) ?? resolve(cachedDetail)
}

/// 异步补全失败保留已有标签（seed），只有成功返回的非空标签才会覆盖；空标签不渲染角标。
func mergeCollectionEpisodeAccessLabel(seed: String?, asyncResolved: String?, asyncSucceeded: Bool) -> String? {
    if asyncSucceeded, let resolved = asyncResolved?.trimmingCharacters(in: .whitespacesAndNewlines), !resolved.isEmpty { return resolved }
    let preserved = seed?.trimmingCharacters(in: .whitespacesAndNewlines)
    return preserved?.isEmpty == false ? preserved : nil
}

func shouldShowCollectionAccessBadge(label: String?) -> Bool {
    guard let label = label else { return false }
    return !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}