import Foundation

/// 上游 settings/SettingsItemAnchor.kt 的 Swift 对照：设置项搜索定位高亮（命中搜索词时滚动到该项并闪烁边框；动画时长固定，离屏不触发）。
struct SettingsItemAnchorHighlightSpec: Equatable {
    var itemKey: String
    var searchQuery: String
    var isHighlighted: Bool
    var highlightDurationMillis: Int64 = 900
    var requestsBringIntoView: Bool
}

func shouldHighlightSettingsAnchorItem(itemKey: String, itemTitle: String, searchQuery: String) -> Bool {
    let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if query.isEmpty { return false }
    return itemKey.lowercased() == query || itemTitle.lowercased().contains(query)
}

func resolveSettingsItemAnchorHighlightSpec(itemKey: String, itemTitle: String, searchQuery: String, isOnScreen: Bool) -> SettingsItemAnchorHighlightSpec {
    let hit = shouldHighlightSettingsAnchorItem(itemKey: itemKey, itemTitle: itemTitle, searchQuery: searchQuery)
    return SettingsItemAnchorHighlightSpec(itemKey: itemKey, searchQuery: searchQuery, isHighlighted: hit, requestsBringIntoView: hit && isOnScreen)
}