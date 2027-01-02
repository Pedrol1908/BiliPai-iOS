import Foundation

/// 上游 video/companion/CompanionInsightLoader.kt 的 Swift 对照：伴侣洞察加载（分段并发上限 4、按内容过滤规则筛选评论/弹幕、账号作用域隔离与取消透传）。
let MAX_CONCURRENT_INSIGHT_SEGMENTS = 4

struct CompanionInsightLoaderSpec: Equatable {
    var kind: String
    var accountScope: String
    var maxConcurrentSegments: Int = MAX_CONCURRENT_INSIGHT_SEGMENTS
    var segmentCount: Int
    var appliesContentFilterRules: Bool = true
    var canLoad: Bool
}

func resolveCompanionInsightLoaderSpec(kind: String, accountScope: String, segmentCount: Int, hasSourceData: Bool) -> CompanionInsightLoaderSpec {
    CompanionInsightLoaderSpec(kind: kind, accountScope: accountScope, segmentCount: max(segmentCount, 0), canLoad: hasSourceData && !kind.isEmpty && !accountScope.isEmpty)
}

func shouldReuseCompanionInsightCache(cachedAccountScope: String, currentAccountScope: String, cachedGeneration: Int64, currentGeneration: Int64) -> Bool {
    cachedAccountScope == currentAccountScope && cachedGeneration == currentGeneration
}

func shouldPropagateCompanionInsightCancellation() -> Bool { true }