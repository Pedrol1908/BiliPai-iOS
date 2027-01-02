import Foundation

/// 上游 bangumi/BangumiHubSkeletons.kt 的 Swift 对照：番剧中心骨架（横幅、标签行、网格卡片数与标题行，使用静态占位块）。
struct BangumiHubSkeletonsSpec: Equatable {
    var showsBanner: Bool = true
    var tabCount: Int = 4
    var gridCardCount: Int
    var columns: Int
    var titleLineCount: Int = 2
    var usesStaticBlocks: Bool = true
}

func resolveBangumiHubSkeletonsSpec(columns: Int, viewportHeightDp: Float) -> BangumiHubSkeletonsSpec {
    let c = max(columns, 1)
    let rows = max(Int(viewportHeightDp / 240), 1) + 1
    return BangumiHubSkeletonsSpec(gridCardCount: c * rows, columns: c)
}

func shouldShowBangumiHubEmptyState(isLoading: Bool, itemCount: Int) -> Bool { !isLoading && itemCount == 0 }