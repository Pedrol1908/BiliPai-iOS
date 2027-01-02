import Foundation

/// 上游 following/FansListScreen.kt 的 Swift 对照：粉丝列表页（ViewModel key fans_{mid}、账号身份不匹配回退 loading 状态、首载/强制刷新/加载更多/移除粉丝入口映射）。
func makeFansListViewModelKeySpec(mid: Int64) -> String {
    "fans_\(mid)"
}

func shouldUseFansListModelStateSpec(modelIdentityMid: Int64, modelIdentityGeneration: Int64, currentIdentityMid: Int64, currentIdentityGeneration: Int64) -> Bool {
    modelIdentityMid == currentIdentityMid && modelIdentityGeneration == currentIdentityGeneration
}

func shouldStartFansListInitialLoadSpec(hasLoaded: Bool) -> Bool {
    !hasLoaded
}

func resolveFansListLoadRequestSpec(isRefreshAction: Bool) -> (forceRefresh: Bool, showLoading: Bool) {
    isRefreshAction ? (true, false) : (false, false)
}