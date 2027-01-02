import Foundation

/// 上游 video/screen/TabletOwnerUploadsViewModel.kt 的 Swift 对照：平板 UP 主投稿列表加载状态、账号切换取消与每页 30 条分页去重。
struct TabletOwnerUploadsState: Equatable {
    var mid: Int64 = 0
    var accountId: String? = nil
    var videos: [SpaceVideoItemInput] = []
    var loading: Bool = true
    var failed: Bool = false
    var hasMore: Bool = false
}

let TABLET_OWNER_UPLOADS_PAGE_SIZE = 30

func shouldLoadTabletOwnerUploads(state: TabletOwnerUploadsState, mid: Int64, accountMatches: Bool, isCollectionActive: Bool) -> Bool {
    if mid <= 0 || !accountMatches { return false }
    if state.mid == mid && state.loading && isCollectionActive { return false }
    return true
}

func startTabletOwnerUploadsLoad(mid: Int64, accountId: String) -> TabletOwnerUploadsState {
    TabletOwnerUploadsState(mid: mid, accountId: accountId, videos: [], loading: true, failed: false, hasMore: false)
}

func applyTabletOwnerUploadsPage(state: inout TabletOwnerUploadsState, incoming: [SpaceVideoItemInput], total: Int, page: Int, pageSize: Int = TABLET_OWNER_UPLOADS_PAGE_SIZE, reset: Bool = false) {
    let base = reset ? [] : state.videos
    var seen = Set(base.map { $0.bvid })
    var merged = base
    for item in incoming where item.bvid.isEmpty ? false : seen.insert(item.bvid).inserted {
        merged.append(item)
    }
    state.videos = merged
    state.loading = false
    state.failed = false
    state.hasMore = page * max(pageSize, 1) < total
}

func applyTabletOwnerUploadsFailure(state: inout TabletOwnerUploadsState) {
    state.loading = false
    state.failed = true
}

func shouldCancelTabletOwnerUploadsOnAccountChange(loadedAccountId: String?, currentAccountId: String) -> Bool {
    loadedAccountId != nil && loadedAccountId != currentAccountId
}