import Foundation

/// 上游 home/HomePublishTimePrefetch.kt 的 Swift 对照：首页发布时间预取（150ms 节流、信号量并发 1、跳步阈值=列数×2、飞速滑过不预取清空目标；跳过已有 pubdate/不可补取/无 bvid 且 aid≤0/已有详情缓存/记忆拒绝的条目）。
let PUBLISH_TIME_PREFETCH_INTERVAL_MS: Int64 = 150
let PUBLISH_TIME_PREFETCH_CONCURRENCY = 1

func resolvePublishTimePrefetchJumpStepSpec(columns: Int) -> Int {
    max(columns, 1) * 2
}

func shouldClearPublishTimePrefetchTargetsOnFastJumpSpec(isScrolling: Bool, visibleFirst: Int?, previousFirst: Int?, columns: Int) -> Bool {
    guard isScrolling, let visible = visibleFirst, let previous = previousFirst else { return false }
    return abs(visible - previous) > resolvePublishTimePrefetchJumpStepSpec(columns: columns)
}

func shouldCreatePublishTimePrefetchTargetSpec(pubdate: Int64, canFetchPublishTime: Bool, bvid: String, aid: Int64, hasCachedDetail: Bool, memoryAllows: Bool) -> Bool {
    if pubdate > 0 { return false }
    if !canFetchPublishTime { return false }
    if bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && aid <= 0 { return false }
    if hasCachedDetail { return false }
    return memoryAllows
}