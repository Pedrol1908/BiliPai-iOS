import Foundation

/// 上游 HomeFeedScrollRestorePolicy.kt 的 Swift 对照：首页滚动锚点捕获/返回目标校准/恢复计划与底栏占位。
struct HomeFeedScrollAnchor: Equatable {
    var category: HomeCategory
    var popularSubCategory: PopularSubCategory
    var firstVisibleItemIndex: Int
    var firstVisibleItemScrollOffset: Int
    var headerOffsetPx: Float
    var regularGrid: Bool = true
    var firstVisibleVideoKey: String? = nil
    var viewportWidthPx: Int = 0
    var columns: Int = 0
    var anchorItemViewportY: Int? = nil
}

struct HomeFeedScrollRestorePlan: Equatable {
    let restoreGrid: Bool
    let restoreHeader: Bool
}

enum SettingsBottomBarVisibilityMode: Equatable {
    case alwaysHidden, alwaysVisible, scrollHide
}

enum HomeFeedScrollRestorePolicy {
    static func captureHomeFeedScrollAnchor(category: HomeCategory, popularSubCategory: PopularSubCategory, firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, headerOffsetPx: Float, regularGrid: Bool = true, firstVisibleVideoKey: String? = nil, viewportWidthPx: Int = 0, columns: Int = 0, anchorItemViewportY: Int? = nil) -> HomeFeedScrollAnchor {
        HomeFeedScrollAnchor(category: category, popularSubCategory: popularSubCategory, firstVisibleItemIndex: max(firstVisibleItemIndex, 0), firstVisibleItemScrollOffset: max(firstVisibleItemScrollOffset, 0), headerOffsetPx: headerOffsetPx, regularGrid: regularGrid, firstVisibleVideoKey: firstVisibleVideoKey, viewportWidthPx: viewportWidthPx, columns: columns, anchorItemViewportY: anchorItemViewportY)
    }

    static func resolveReturnTarget(anchor: HomeFeedScrollAnchor, currentVideoIndex: Int?, currentRegularGrid: Bool, currentViewportWidthPx: Int, currentColumns: Int) -> HomeFeedScrollAnchor? {
        if anchor.firstVisibleVideoKey == nil { return anchor }
        guard let currentVideoIndex = currentVideoIndex else { return nil }
        let sameLayout = anchor.regularGrid == currentRegularGrid && (anchor.columns == 0 || anchor.columns == currentColumns) && (anchor.viewportWidthPx == 0 || currentViewportWidthPx == anchor.viewportWidthPx)
        var updated = anchor
        updated.regularGrid = currentRegularGrid
        updated.firstVisibleItemIndex = currentVideoIndex
        updated.firstVisibleItemScrollOffset = sameLayout ? anchor.firstVisibleItemScrollOffset : 0
        updated.anchorItemViewportY = sameLayout ? anchor.anchorItemViewportY : nil
        return updated
    }

    static func resolveHomeWaterfallReturnScrollDeltaPx(savedViewportY: Int?, currentViewportY: Int?, offsetTolerancePx: Int = 1) -> Int? {
        guard let savedViewportY = savedViewportY, let currentViewportY = currentViewportY else { return nil }
        let delta = currentViewportY - savedViewportY
        return abs(delta) > offsetTolerancePx ? delta : 0
    }

    static func shouldRestoreHomeFeedScrollAnchor(isTopLevelActive: Bool, hasSyncedPagerWithState: Bool, anchor: HomeFeedScrollAnchor?) -> Bool {
        isTopLevelActive && hasSyncedPagerWithState && anchor != nil
    }

    static func resolveHomeFeedScrollRestorePlan(currentIndex: Int, currentOffset: Int, currentHeaderOffsetPx: Float, anchor: HomeFeedScrollAnchor, offsetTolerancePx: Int = 1, headerTolerancePx: Float = 0.5, currentRegularGrid: Bool = true) -> HomeFeedScrollRestorePlan {
        let restoreGrid = currentRegularGrid == anchor.regularGrid && (currentIndex != anchor.firstVisibleItemIndex || abs(currentOffset - anchor.firstVisibleItemScrollOffset) > offsetTolerancePx)
        let restoreHeader = abs(currentHeaderOffsetPx - anchor.headerOffsetPx) > headerTolerancePx
        return HomeFeedScrollRestorePlan(restoreGrid: restoreGrid, restoreHeader: restoreHeader)
    }

    static func shouldReserveHomeBottomBarListPadding(useSideNavigation: Bool, bottomBarVisibilityMode: SettingsBottomBarVisibilityMode) -> Bool {
        if useSideNavigation { return false }
        switch bottomBarVisibilityMode {
        case .alwaysHidden: return false
        case .alwaysVisible, .scrollHide: return true
        }
    }
}