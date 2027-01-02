import Foundation

/// 上游 live/LiveFollowingScreen.kt 的 Swift 对照：直播关注页（网格列数、下拉刷新、空态、开播状态与观众数、排序与登录门槛）。
struct LiveFollowingScreenSpec: Equatable {
    var columns: Int
    var items: [String]
    var isRefreshing: Bool
    var showsEmptyState: Bool
    var requiresLogin: Bool
    var sortMode: String
    var hasLive: Bool
}

func resolveLiveFollowingScreenSpec(windowWidthDp: Float, itemCount: Int, loggedIn: Bool, isRefreshing: Bool, liveCount: Int, sortMode: String) -> LiveFollowingScreenSpec {
    let columns: Int = windowWidthDp >= 840 ? 3 : (windowWidthDp >= 600 ? 2 : 2)
    let requiresLogin = !loggedIn
    let showsEmpty = loggedIn && itemCount == 0 && !isRefreshing
    return LiveFollowingScreenSpec(columns: columns, items: Array(repeating: "", count: max(itemCount, 0)), isRefreshing: isRefreshing, showsEmptyState: showsEmpty, requiresLogin: requiresLogin, sortMode: sortMode, hasLive: liveCount > 0)
}

func shouldShowLiveFollowingRefreshError(isRefreshing: Bool, errorMessage: String?) -> Bool {
    !isRefreshing && !(errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
}