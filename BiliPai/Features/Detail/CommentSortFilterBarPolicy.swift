import Foundation

/// 上游 video/ui/components/CommentSortFilterBar.kt 的 Swift 对照：评论排序/筛选栏（热门/最新、全部/UP/高能筛选、搜索按钮、选中态与无障碍角色）。
struct CommentSortFilterBarSpec: Equatable {
    var sortMode: String
    var filterMode: String
    var showsSearchButton: Bool
    var sortOptions: [String] = ["HOT", "LATEST"]
    var filterOptions: [String] = ["ALL", "UP", "ENERGY"]
    var showsFilter: Bool
}

func resolveCommentSortFilterBarSpec(sortMode: String, filterMode: String, hasUpFilter: Bool, hasEnergyFilter: Bool) -> CommentSortFilterBarSpec {
    var filters = ["ALL"]
    if hasUpFilter { filters.append("UP") }
    if hasEnergyFilter { filters.append("ENERGY") }
    let sort = ["HOT", "LATEST"].contains(sortMode) ? sortMode : "HOT"
    let filter = filters.contains(filterMode) ? filterMode : "ALL"
    return CommentSortFilterBarSpec(sortMode: sort, filterMode: filter, showsSearchButton: true, filterOptions: filters, showsFilter: filters.count > 1)
}

func resolveCommentSortFilterToggle(current: String, tapped: String, options: [String]) -> String {
    options.contains(tapped) ? tapped : current
}