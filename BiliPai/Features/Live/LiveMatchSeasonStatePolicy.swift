import Foundation

/// 上游 live/LiveMatchSeasonViewModel.kt 的 Swift 对照：直播赛事赛季状态（同 seasonId 不重复启动；切换取消旧任务并重置分页；积分榜分组回退单组；赛程分页与错误）。
struct LiveMatchSeasonState: Equatable {
    var seasonId: Int64? = nil
    var loading: Bool = true
    var error: String? = nil
    var scheduleLoading: Bool = true
    var scheduleError: String? = nil
    var hasMore: Bool = false
    var page: Int = 0
}

func shouldStartLiveMatchSeason(_ state: LiveMatchSeasonState, id: Int64) -> Bool { state.seasonId != id }

func resolveLiveMatchSeasonStart(_ state: inout LiveMatchSeasonState, id: Int64) -> Bool {
    if state.seasonId == id { return false }
    state = LiveMatchSeasonState(seasonId: id, loading: true, error: nil, scheduleLoading: true, scheduleError: nil, hasMore: false, page: 0)
    return true
}

func resolveLiveMatchStandingGroups(grouped: Bool, groups: [[String]], teams: [String]) -> [[String]] {
    if grouped { return groups.isEmpty ? [[]] : groups }
    return [teams]
}

func resolveLiveMatchSeasonDetailLoaded(_ state: inout LiveMatchSeasonState, errorMessage: String?) {
    state.loading = false
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    state.error = trimmed.isEmpty ? nil : trimmed
}

func resolveLiveMatchSeasonSchedulePageLoaded(_ state: inout LiveMatchSeasonState, page: Int, hasMore: Bool, errorMessage: String?) {
    state.page = page
    state.hasMore = hasMore
    state.scheduleLoading = false
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    state.scheduleError = trimmed.isEmpty ? nil : trimmed
}

func shouldLoadMoreLiveMatchSchedule(_ state: LiveMatchSeasonState) -> Bool { state.hasMore && !state.scheduleLoading }