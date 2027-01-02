import Foundation

/// 上游 settings/AssistantDynamicDigest.kt 的 Swift 对照：助手动态摘要（单账号单条缓存、过滤规则筛选、粒度与敏感密钥检查、无内容回退文案）。
struct AssistantDynamicDigestSpec: Equatable {
    var accountLabel: String
    var granularity: String
    var itemCount: Int
    var summaryText: String
    var cacheMaxEntries: Int = 1
    var cacheMaxAgeMs: Int64 = 0
    var blocksSensitiveSecret: Bool = true
}

func resolveAssistantDynamicDigestSpec(accountLabel: String, granularity: String, filteredItems: [String], hasSensitiveSecret: Bool) -> AssistantDynamicDigestSpec {
    let text: String
    if hasSensitiveSecret { text = "检测到疑似敏感密钥，已跳过摘要" }
    else if filteredItems.isEmpty { text = "暂无可用动态摘要" }
    else { text = "\(accountLabel) 的动态摘要（\(granularity)）：\(filteredItems.count) 条" }
    return AssistantDynamicDigestSpec(accountLabel: accountLabel, granularity: granularity, itemCount: filteredItems.count, summaryText: text)
}

func shouldReuseCachedAssistantDynamicDigest(entryAccountMid: Int64, currentAccountMid: Int64, ageMs: Int64) -> Bool {
    entryAccountMid == currentAccountMid && ageMs <= 0
}