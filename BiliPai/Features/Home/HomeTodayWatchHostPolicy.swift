import Foundation

/// 上游 home/HomeTodayWatchHost.kt 的 Swift 对照：今日推荐内容宿主（仅“推荐”分类订阅；非推荐页返回默认禁用态；不允许更新时只读快照）。
struct HomeTodayWatchContentState: Equatable {
    var enabled: Bool = false
    var mode: String = "RELAX"
    var plan: String? = nil
    var loading: Bool = false
    var error: String? = nil
    var collapsed: Bool = false
}

func resolveHomeTodayWatchContentState(categoryName: String, updatesAllowed: Bool, liveState: HomeTodayWatchContentState) -> HomeTodayWatchContentState {
    if categoryName != "RECOMMEND" { return HomeTodayWatchContentState() }
    return liveState
}

func shouldSubscribeHomeTodayWatchUpdates(categoryName: String, updatesAllowed: Bool) -> Bool {
    categoryName == "RECOMMEND" && updatesAllowed
}