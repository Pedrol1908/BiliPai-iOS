import Foundation

/// 上游 live/LiveAreaDetailScreen.kt 的 Swift 对照：直播分区详情页（分区 Tab 三元组、房间分页状态 1 起始、加载/更多/错误与初始化标记）。
struct LiveAreaTabSpec: Equatable { var id: Int; var parentId: Int; var title: String; var cover: String }

struct LiveAreaRoomPageStateSpec: Equatable {
    var roomCount: Int
    var tagCount: Int
    var sortType: String?
    var loading: Bool
    var loadingMore: Bool
    var hasMore: Bool
    var nextPage: Int
    var errorMessage: String?
    var moreErrorMessage: String?
    var initialized: Bool
}

func resolveLiveAreaRoomPageStateSpec(roomCount: Int, tagCount: Int, sortType: String?, loading: Bool, loadingMore: Bool, hasMore: Bool, nextPage: Int, errorMessage: String?, moreErrorMessage: String?, initialized: Bool) -> LiveAreaRoomPageStateSpec {
    let error = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let moreError = moreErrorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return LiveAreaRoomPageStateSpec(roomCount: max(roomCount, 0), tagCount: max(tagCount, 0), sortType: sortType, loading: loading, loadingMore: loadingMore, hasMore: hasMore, nextPage: max(nextPage, 1), errorMessage: error.isEmpty ? nil : error, moreErrorMessage: moreError.isEmpty ? nil : moreError, initialized: initialized)
}

func resolveLiveAreaTabSelectionSpec(tabs: [(id: Int, parentId: Int, title: String, cover: String)], selectedId: Int?) -> LiveAreaTabSpec? {
    let match = tabs.first(where: { $0.id == selectedId }) ?? tabs.first
    guard let tab = match else { return nil }
    return LiveAreaTabSpec(id: tab.id, parentId: tab.parentId, title: tab.title, cover: tab.cover)
}