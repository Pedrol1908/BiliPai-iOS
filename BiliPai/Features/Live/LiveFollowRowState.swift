import Foundation

/// 上游 live/LiveFollowRowState.kt 的 Swift 对照：关注横栏位置与已处理刷新轮次一起保存；重挂载不重复消费旧的刷新完成状态。
struct LiveFollowRowState: Equatable {
    var accountIdentity: String = ""
    var handledRefreshCompletion: Int64 = 0
    var scrollToTopCount: Int = 0

    mutating func switchAccount(_ identity: String) {
        guard identity != accountIdentity else { return }
        accountIdentity = identity
        handledRefreshCompletion = 0
        scrollToTopCount = 0
    }

    /// 返回 true 表示需要把横栏滚回第 0 项。
    mutating func onRefreshCompletion(_ refreshCompletion: Int64) -> Bool {
        if refreshCompletion > handledRefreshCompletion {
            handledRefreshCompletion = refreshCompletion
            scrollToTopCount += 1
            return true
        }
        return false
}
}