import Foundation

/// 上游 space/SpaceWebVideosScreen.kt 的 Swift 对照：空间网页投稿列表（排序图标映射 pubdate/desc→时钟、asc→历史、click→播放圈、stow→星标、其它→时钟；合集内排序 desc/asc 否则三类排序；初始化键 mid+collectionType+collectionId+账号；listRevision>0 才回顶；距末尾 3 项触发 append；翻页按钮门控与页码文案 0 / 0 与 — / —；下拉刷新仅在加载中且列表空；自适应网格 360dp；排序模糊过渡 descending 取 order=="asc"）。
func resolveSpaceWebSortIconKindSpec(order: String) -> String {
    switch order {
    case "pubdate", "desc": return "schedule"
    case "asc": return "history"
    case "click": return "playCircle"
    case "stow": return "star"
    default: return "schedule"
    }
}

func resolveSpaceWebSortOrdersSpec(collectionType: String) -> [String] {
    collectionType.isEmpty() ? ["pubdate", "click", "stow"] : ["desc", "asc"]
}

func resolveSpaceWebSortOrderLabelsSpec(collectionType: String) -> [String] {
    collectionType.isEmpty()
        ? ["w14_spc_sort_newest_pub", "w14_spc_sort_most_played", "w14_spc_sort_most_fav"]
        : ["w14_default", "w14_spc_sort_reverse"]
}

func resolveSpaceWebInitKeySpec(mid: Int64, collectionType: String, collectionId: Int64, accountMid: Int64) -> String {
    "\(mid)|\(collectionType)|\(collectionId)|\(accountMid)"
}

func shouldScrollToTopSpaceWebListSpec(listRevision: Int, displayedRevision: Int) -> Bool {
    listRevision != displayedRevision && listRevision > 0
}

func shouldAppendSpaceWebVideosSpec(totalItemsCount: Int, lastVisibleIndex: Int) -> Bool {
    totalItemsCount > 1 && lastVisibleIndex >= totalItemsCount - 3
}

struct SpaceWebPagingControlsSpec: Equatable {
    let prevEnabled: Bool
    let jumpEnabled: Bool
    let nextEnabled: Bool
}

func resolveSpaceWebPagingControlsSpec(isLoading: Bool, page: Int, totalPages: Int?, hasMore: Bool) -> SpaceWebPagingControlsSpec {
    SpaceWebPagingControlsSpec(
        prevEnabled: !isLoading && page > 1,
        jumpEnabled: !isLoading && (totalPages ?? 0) > 0,
        nextEnabled: !isLoading && hasMore
    )
}

func resolveSpaceWebPageLabelSpec(page: Int, totalPages: Int?) -> String {
    guard let total = totalPages else { return "— / —" }
    if total == 0 { return "0 / 0" }
    return "\(page) / \(total)"
}

func resolveSpaceWebCountLabelKeySpec(count: Int?) -> String {
    count == nil ? "w14_spc_count_pending" : "w14_spc_total_videos_fmt"
}

func shouldShowSpaceWebRefreshSpec(isLoading: Bool, itemCount: Int) -> Bool {
    isLoading && itemCount == 0
}

func isSpaceWebTagSelectedSpec(tagTid: Int64, tagSpecialType: Int, currentTid: Int64, currentSpecialType: Int) -> Bool {
    tagTid == currentTid && tagSpecialType == currentSpecialType
}

func resolveSpaceWebSortDescendingSpec(order: String) -> Bool {
    order == "asc"
}

let SPACE_WEB_GRID_MIN_COLUMN_WIDTH_DP: Float = 360

func isSpaceWebCollectionSortSpec(collectionType: String) -> Bool {
    !collectionType.isEmpty()
}