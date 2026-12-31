import Foundation

/// 上游 TodayWatchStartupRevealPolicy.kt 的 Swift 对照：冷启动自动曝光今日推荐单判定。
enum TodayWatchStartupRevealDecision: Equatable { case wait, reveal, skip }

enum TodayWatchStartupRevealPolicy {
    static let startupRevealWindowMs: Int64 = 20_000
    static let nearTopOffsetPx = 48

    static func decideTodayWatchStartupReveal(startupElapsedMs: Int64, isPluginEnabled: Bool, currentCategoryIsRecommend: Bool, hasTodayPlan: Bool, firstVisibleItemIndex: Int, firstVisibleItemOffset: Int) -> TodayWatchStartupRevealDecision {
        if startupElapsedMs >= startupRevealWindowMs { return .skip }
        if !isPluginEnabled || !hasTodayPlan || !currentCategoryIsRecommend { return .wait }
        let alreadyNearTop = firstVisibleItemIndex == 0 && firstVisibleItemOffset <= nearTopOffsetPx
        return alreadyNearTop ? .skip : .reveal
    }
}