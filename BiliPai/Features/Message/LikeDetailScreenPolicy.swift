import Foundation

/// 上游 message/feed/LikeDetailScreen.kt 的 Swift 对照：点赞详情页（按账号作用域加载、下拉刷新、列表与空态、错误重试、顶部栏返回）。
struct LikeDetailScreenSpec: Equatable {
    var accountMid: Int64
    var items: [String]
    var isLoading: Bool
    var isRefreshing: Bool
    var error: String?
    var showsEmptyState: Bool
    var canRetry: Bool
}

func resolveLikeDetailScreenSpec(accountMid: Int64, items: [String], isLoading: Bool, isRefreshing: Bool, error: String?) -> LikeDetailScreenSpec {
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return LikeDetailScreenSpec(accountMid: accountMid, items: items, isLoading: isLoading, isRefreshing: isRefreshing, error: trimmed.isEmpty ? nil : trimmed, showsEmptyState: !isLoading && trimmed.isEmpty && items.isEmpty, canRetry: !trimmed.isEmpty)
}

func resolveLikeDetailRefreshResult(items: [String], error: String?, isRefreshing: Bool) -> (items: [String], isRefreshing: Bool) {
    if error != nil { return (items, false) }
    return (items, false)
}

func shouldScopeLikeDetailRequestsToAccount(isAccountSwitch: Bool) -> Bool { isAccountSwitch }