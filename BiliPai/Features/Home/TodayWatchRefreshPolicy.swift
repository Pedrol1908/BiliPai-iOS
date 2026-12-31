import Foundation

/// 上游 TodayWatchRefreshPolicy.kt 的 Swift 对照：今日推荐单自动重建条件与手动刷新已消费视频收集。
enum TodayWatchRefreshPolicy {
    static func shouldAutoRebuildTodayWatchPlan(currentCategoryIsRecommend: Bool, isTodayWatchEnabled: Bool, isTodayWatchCollapsed: Bool) -> Bool {
        if !isTodayWatchEnabled { return false }
        if isTodayWatchCollapsed { return false }
        return currentCategoryIsRecommend
    }

    static func collectConsumedForManualRefresh(planVideoBvids: [String], previewLimit: Int) -> Set<String> {
        let safeLimit = max(previewLimit, 1)
        let consumed = planVideoBvids.prefix(safeLimit).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        return Set(consumed)
    }
}