import Foundation

/// 上游 HomeMemoryRecovery.kt 的 Swift 对照：首页内存恢复快照模型、支持分类、锚点索引与版式变化后的偏移恢复。
struct HomeFeedScrollAnchorMemory: Codable, Equatable {
    var key: String
    var scrollOffsetDp: Float
    var regularLayout: Bool
    var viewportWidthPx: Int
    var columns: Int
    var density: Float
    var fontScale: Float
}

struct HomeMemoryVideo: Codable, Equatable {
    var bvid: String = ""
    var title: String = ""
}

struct HomeFeedMemorySnapshot: Codable, Equatable {
    var id: String
    var category: String
    var popularSubCategory: String
    var videos: [HomeMemoryVideo]
    var pageIndex: Int
    var hasMore: Bool
    var recommendRequestIndex: Int
    var followOffset: String? = nil
    var followBaseline: String? = nil
    var anchor: HomeFeedScrollAnchorMemory? = nil
    var headerOffsetDp: Float = 0
    var tabsCollapsed: Bool = false
    var recommendationFeedKey: String? = nil
    var recommendSourceCursors: [String: Int] = [:]
}

struct HomeMemoryDensity: Equatable {
    var density: Float
    var fontScale: Float
}

enum HomeMemoryRecoveryPolicy {
    static func supportsHomeFeedMemoryRecovery(category: HomeCategory) -> Bool {
        category != .live && category != .anime
    }

    static func resolveHomeMemoryAnchorIndex(anchor: HomeFeedScrollAnchorMemory, videoKeys: [String], headerItemCount: Int, dividerIndex: Int?) -> Int? {
        guard let videoIndex = videoKeys.firstIndex(of: anchor.key) else { return nil }
        var gridIndex = headerItemCount + videoIndex
        if let divider = dividerIndex, divider <= videoIndex { gridIndex += 1 }
        return gridIndex
    }

    static func resolveHomeMemoryScrollOffsetPx(anchor: HomeFeedScrollAnchorMemory, regularLayout: Bool, viewportWidthPx: Int, columns: Int, density: HomeMemoryDensity) -> Int {
        let sameLayout = anchor.regularLayout == regularLayout && anchor.viewportWidthPx == viewportWidthPx && anchor.columns == columns && anchor.density == density.density && anchor.fontScale == density.fontScale
        if !sameLayout { return 0 }
        return Int((anchor.scrollOffsetDp * density.density).rounded())
    }
}