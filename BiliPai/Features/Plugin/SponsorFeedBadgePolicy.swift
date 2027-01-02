import Foundation

/// 上游 plugin/SponsorFeedBadge.kt 的 Swift 对照：首页 SponsorBlock 标记（插件启用与分类过滤、页面可见时才查询、缓存与徽标标签）。
struct SponsorFeedBadgeSpec: Equatable {
    var visible: Bool
    var badgeLabel: String
    var bvid: String
    var canQueryWhenPageInactive: Bool = false
    var respectsEnabledCategories: Bool = true
    var usesCache: Bool = true
}

func resolveSponsorFeedBadgeSpec(bvid: String, pluginEnabled: Bool, pageVisible: Bool, auxiliaryWorkAllowed: Bool, segmentCategories: [String], enabledCategories: Set<String>) -> SponsorFeedBadgeSpec {
    let matched = segmentCategories.contains { enabledCategories.contains($0) }
    let visible = pluginEnabled && pageVisible && auxiliaryWorkAllowed && matched && !bvid.isEmpty
    return SponsorFeedBadgeSpec(visible: visible, badgeLabel: visible ? "含赞助片段" : "", bvid: bvid)
}

func shouldQuerySponsorFeedBadge(pageImageLoadingAllowed: Bool, hasBvid: Bool) -> Bool { pageImageLoadingAllowed && hasBvid }
func resolveSponsorBadgeCacheKey(bvid: String, enabledCategories: Set<String>) -> String {
    "\(bvid)|" + enabledCategories.sorted().joined(separator: ",")
}