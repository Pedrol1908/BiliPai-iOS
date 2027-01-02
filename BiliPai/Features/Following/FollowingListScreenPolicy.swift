import Foundation

/// 上游 following/FollowingListScreen.kt 的 Swift 对照：关注列表（全选切换、批量取关提示、跳过重载条件、刷新失败保留旧数据、可重试错误关键词、分组初始选择与 0 号默认分组剔除、50 每页/320ms 间隔/3 次重试/900ms 退避）。
let SPECIAL_FOLLOW_TAG_ID: Int64 = -10
let DEFAULT_FOLLOW_TAG_ID: Int64 = 0
let FOLLOW_GROUP_META_FETCH_INTERVAL_MS: Int64 = 80
let FOLLOWING_PAGE_SIZE = 50
let FOLLOWING_CACHE_CONTROL = "no-cache, no-store"
let BATCH_UNFOLLOW_INTERVAL_MS: Int64 = 320
let BATCH_UNFOLLOW_MAX_ATTEMPTS = 3
let BATCH_UNFOLLOW_RETRY_BASE_DELAY_MS: Int64 = 900

struct FollowingRefreshFailureStateSpec: Equatable {
    let keepsSuccess: Bool
    let message: String?
    let isLoadingMore: Bool
}

func toggleFollowingSelectionSpec(current: Set<Int64>, mid: Int64) -> Set<Int64> {
    if current.contains(mid) {
        var next = current
        next.remove(mid)
        return next
    }
    var next = current
    next.insert(mid)
    return next
}

func resolveFollowingSelectAllSpec(visibleMids: [Int64], currentSelected: Set<Int64>) -> Set<Int64> {
    let visibleSet = Set(visibleMids)
    if visibleSet.isEmpty { return currentSelected }
    let allSelected = visibleSet.allSatisfy { currentSelected.contains($0) }
    return allSelected ? currentSelected.subtracting(visibleSet) : currentSelected.union(visibleSet)
}

func buildBatchUnfollowResultMessageSpec(successCount: Int, failedCount: Int) -> String {
    if failedCount == 0 { return "已取消关注 \(successCount) 位 UP 主" }
    if successCount == 0 { return "批量取关失败，请稍后重试" }
    return "已取消关注 \(successCount) 位，\(failedCount) 位失败"
}

func shouldSkipFollowingReloadSpec(cachedMid: Int64, targetMid: Int64, isSuccessOrLoading: Bool, forceRefresh: Bool) -> Bool {
    if forceRefresh { return false }
    if cachedMid != targetMid { return false }
    return isSuccessOrLoading
}

func resolveFollowingRefreshFailureStateSpec(hasSuccessWithUsers: Bool, message: String) -> FollowingRefreshFailureStateSpec {
    if hasSuccessWithUsers {
        return FollowingRefreshFailureStateSpec(keepsSuccess: true, message: nil, isLoadingMore: false)
    }
    return FollowingRefreshFailureStateSpec(keepsSuccess: false, message: message, isLoadingMore: false)
}

func isRetryableBatchOperationErrorSpec(message: String?) -> Bool {
    let text = message ?? ""
    if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    if text.contains("频繁") || text.contains("过快") || text.contains("风控") || text.contains("稍后") || text.contains("-412") || text.contains("-352") {
        return true
    }
    let lower = text.lowercased()
    return lower.contains("too many") || lower.contains("rate")
}

func resolveFollowGroupInitialSelectionSpec(groupSets: [[Int64]]) -> Set<Int64> {
    if groupSets.isEmpty { return [] }
    let normalized = groupSets.map { Set($0.filter { $0 != 0 }) }
    guard let first = normalized.first else { return [] }
    let allSame = normalized.allSatisfy { $0 == first }
    return allSame ? first : []
}

func hasMixedFollowGroupSelectionSpec(groupSets: [[Int64]]) -> Bool {
    if groupSets.isEmpty { return false }
    let normalized = groupSets.map { Set($0.filter { $0 != 0 }) }
    return Set(normalized).count > 1
}