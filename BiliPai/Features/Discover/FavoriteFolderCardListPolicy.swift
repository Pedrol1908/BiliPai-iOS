import Foundation

/// 上游 list/FavoriteFolderCardList.kt 的 Swift 对照：收藏文件夹双栏（>=840dp 且非紧凑高度/非台面/有文件夹/无搜索才分栏、0.36 主栏比例、详情列数 1-4）。
func resolveUseFavoriteSplitMasterDetail(widthDp: Int, heightIsCompact: Bool, isTabletop: Bool, hasFolders: Bool, hasSearchQuery: Bool) -> Bool {
    widthDp >= 840 && !heightIsCompact && !isTabletop && hasFolders && !hasSearchQuery
}

func resolveFavoriteSplitDetailColumns(detailPaneWidthDp: Int) -> Int {
    if detailPaneWidthDp >= 1120 { return 4 }
    if detailPaneWidthDp >= 780 { return 3 }
    if detailPaneWidthDp >= 460 { return 2 }
    return 1
}

struct FavoriteFolderLayoutSpec: Equatable {
    var useSplitLayout: Bool
    var primaryRatio: Float
    var detailColumns: Int
    var showsEmptyState: Bool
}

func resolveFavoriteFolderLayoutSpec(widthDp: Int, heightIsCompact: Bool, isTabletop: Bool, hasFolders: Bool, hasSearchQuery: Bool, selectedFolderId: Int64?, detailPaneWidthDp: Int, itemCount: Int) -> FavoriteFolderLayoutSpec {
    let split = resolveUseFavoriteSplitMasterDetail(widthDp: widthDp, heightIsCompact: heightIsCompact, isTabletop: isTabletop, hasFolders: hasFolders, hasSearchQuery: hasSearchQuery)
    return FavoriteFolderLayoutSpec(useSplitLayout: split, primaryRatio: 0.36, detailColumns: resolveFavoriteSplitDetailColumns(detailPaneWidthDp: detailPaneWidthDp), showsEmptyState: itemCount == 0 || selectedFolderId == nil)
}