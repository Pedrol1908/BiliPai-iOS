import Foundation

/// 上游 dynamic/DynamicContentFilterProjection.kt 的 Swift 对照：动态时间线与用户投稿共用屏蔽规则判定（黑名单用户 / 关键词 / 过滤范围）。
struct DynamicFilterRuleSnapshot: Equatable {
    var blockedMids: Set<Int64> = []
    var keywordFilteringEnabled: Bool = false
    var scopes: Set<String> = []
    var keywords: [String] = []
    static let dynamicScope = "DYNAMIC"
}

struct DynamicFilterableItem: Equatable {
    let idStr: String
    let authorMid: Int64
    let text: String
}

func extractDynamicFilterText(_ item: DynamicFilterableItem) -> String {
    item.text.trimmingCharacters(in: .whitespacesAndNewlines)
}

func blocksDynamicText(_ text: String, rules: DynamicFilterRuleSnapshot) -> Bool {
    let lowered = text.lowercased()
    return rules.keywords.contains { keyword in
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && lowered.contains(trimmed.lowercased())
    }
}

func firstMatchingSharedDynamicKeyword(_ text: String, rules: DynamicFilterRuleSnapshot) -> String? {
    let lowered = text.lowercased()
    return rules.keywords.first { keyword in
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && lowered.contains(trimmed.lowercased())
    }
}

func shouldKeepDynamicBySharedRules(item: DynamicFilterableItem, rules: DynamicFilterRuleSnapshot) -> Bool {
    if rules.blockedMids.contains(item.authorMid) { return false }
    if rules.keywordFilteringEnabled && rules.scopes.contains(DynamicFilterRuleSnapshot.dynamicScope) && !rules.keywords.isEmpty {
        let text = extractDynamicFilterText(item)
        if !text.isEmpty && blocksDynamicText(text, rules: rules) { return false }
    }
    return true
}