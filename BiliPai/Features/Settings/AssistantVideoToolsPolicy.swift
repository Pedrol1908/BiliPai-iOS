import Foundation

/// 上游 settings/AssistantVideoTools.kt 的 Swift 对照：助手视频工具（工具描述符、参数校验、敏感密钥拦截、搜索时长/排序筛选、按账号缓存与结果脱敏）。
struct AssistantVideoToolsSpec: Equatable {
    var accountMid: Int64
    var toolNames: [String]
    var searchDuration: String
    var searchOrder: String
    var maxResults: Int = 10
    var sanitizesResultForModel: Bool = true
    var blocksSensitiveSecretArgs: Bool = true
}

func resolveAssistantVideoToolsSpec(accountMid: Int64, durationFilter: String, orderFilter: String) -> AssistantVideoToolsSpec {
    AssistantVideoToolsSpec(accountMid: accountMid, toolNames: ["search_video", "get_video_detail", "get_related"], searchDuration: durationFilter, searchOrder: orderFilter)
}

func shouldInvokeAssistantVideoSearch(query: String, argsContainSecret: Bool, accountMid: Int64) -> Bool {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return !trimmed.isEmpty && !argsContainSecret && accountMid > 0
}

func resolveAssistantVideoSearchCacheKey(query: String, duration: String, order: String, accountMid: Int64) -> String {
    "\(accountMid)|\(query.lowercased())|\(duration)|\(order)"
}