import Foundation

/// 上游 settings/FeedSourcePreference.kt 的 Swift 对照：首页来源偏好（来源列表、启用集合、排序、至少保留一个来源、展开/收起与重置）。
let HOME_FEED_SOURCE_OPTIONS = ["RECOMMEND", "POPULAR", "DYNAMIC", "LIVE"]

struct FeedSourcePreferenceSpec: Equatable {
    var sources: [String]
    var enabledSources: [String]
    var expanded: Bool
    var canToggle: Bool
    var requiresAtLeastOne: Bool = true
    var canReset: Bool
}

func resolveFeedSourcePreferenceSpec(enabledSources: Set<String>, expanded: Bool) -> FeedSourcePreferenceSpec {
    let ordered = HOME_FEED_SOURCE_OPTIONS.filter { enabledSources.contains($0) }
    let effective = ordered.isEmpty ? ["RECOMMEND"] : ordered
    return FeedSourcePreferenceSpec(sources: HOME_FEED_SOURCE_OPTIONS, enabledSources: effective, expanded: expanded, canToggle: true, canReset: effective != HOME_FEED_SOURCE_OPTIONS)
}

func resolveFeedSourceToggle(current: Set<String>, source: String, enabled: Bool) -> Set<String> {
    if !HOME_FEED_SOURCE_OPTIONS.contains(source) { return current }
    var next = current
    if enabled { next.insert(source) } else {
        if current.count <= 1 { return current }
        next.remove(source)
    }
    return next
}