import Foundation

/// 上游 live/LiveGridPagination.kt 的 Swift 对照：直播网格分页触发阈值（最后一个可见项进入末尾 4 项内）。
let LIVE_GRID_LOAD_MORE_KEY = "live_grid_load_more"
let LIVE_GRID_LOAD_MORE_THRESHOLD = 4

func shouldTriggerLiveGridLoadMore(enabled: Bool, lastVisibleIndex: Int?, totalItemCount: Int) -> Bool {
    guard enabled, let last = lastVisibleIndex, totalItemCount > 0 else { return false }
    return last >= totalItemCount - LIVE_GRID_LOAD_MORE_THRESHOLD
}