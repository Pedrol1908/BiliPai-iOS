import Foundation

/// 上游 plugin/ContentFilterPreferences.kt 的 Swift 对照：共享内容过滤偏好（首页/直播/搜索/评论作用域规则计数、保存确认、清空与摘要文案）。
struct ContentFilterPreferencesSpec: Equatable {
    var scopes: [String]
    var ruleCountByScope: [String: Int]
    var totalRules: Int
    var showsConfirmDialog: Bool
    var summaryText: String
}

func resolveContentFilterPreferencesSpec(scopes: [String], ruleCountByScope: [String: Int]) -> ContentFilterPreferencesSpec {
    let total = scopes.reduce(0) { $0 + max(ruleCountByScope[$1] ?? 0, 0) }
    let summary = total > 0 ? "已启用 \(total) 条内容过滤规则" : "尚未配置内容过滤规则"
    return ContentFilterPreferencesSpec(scopes: scopes, ruleCountByScope: ruleCountByScope, totalRules: total, showsConfirmDialog: false, summaryText: summary)
}

func resolveContentFilterScopeRuleCount(_ spec: ContentFilterPreferencesSpec) -> Int { max(spec.totalRules, 0) }
func shouldConfirmContentFilterClear(ruleCount: Int) -> Bool { ruleCount > 0 }