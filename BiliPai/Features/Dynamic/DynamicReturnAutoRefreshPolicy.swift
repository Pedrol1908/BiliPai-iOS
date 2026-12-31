import Foundation

/// 上游 DynamicReturnAutoRefreshPolicy.kt 的 Swift 对照：离开动态页达到设定时长后回到页面检测更新。
enum DynamicReturnAutoRefreshPolicy {
    static func resolveReturnAutoRefreshThresholdMs(minutes: Int) -> Int64? {
        let normalized = max(minutes, 0)
        return normalized <= 0 ? nil : Int64(normalized) * 60_000
    }

    static func shouldCheckDynamicUpdatesOnReturn(
        hasLoadedInitialContent: Bool,
        isLoggedIn: Bool,
        selectedUserId: Int64?,
        isRefreshing: Bool,
        isLoading: Bool,
        leftPageAtElapsedMs: Int64?,
        nowElapsedMs: Int64,
        thresholdMs: Int64?
    ) -> Bool {
        if !hasLoadedInitialContent || !isLoggedIn { return false }
        if selectedUserId != nil { return false }
        if isRefreshing || isLoading { return false }
        guard let leftPageAtElapsedMs, let thresholdMs else { return false }
        return (nowElapsedMs - leftPageAtElapsedMs) >= thresholdMs
    }

    static func shouldAutoRefreshAndScrollToTopOnReturn(
        updateCount: Int,
        isPageActive: Bool,
        selectedUserId: Int64?,
        isRefreshing: Bool,
        isLoading: Bool,
        sameAccountSession: Bool
    ) -> Bool {
        if !sameAccountSession || !isPageActive { return false }
        if selectedUserId != nil { return false }
        if isRefreshing || isLoading { return false }
        return updateCount > 0
    }
}
