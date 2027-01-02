import Foundation

/// 上游 home/components/BottomBarSearchLayoutState.kt 的 Swift 对照：底栏搜索布局几何（停靠区/搜索框宽高与间距、最小指示器宽、顶部边缘留白与启动调整间距）。
struct BottomBarSearchGeometrySpec: Equatable {
    var dockWidth: Float
    var dockHeight: Float
    var searchWidth: Float
    var searchHeight: Float
    var gap: Float
    var launchAdjustedGap: Float
    var shellHeight: Float
    var minimumIndicatorWidth: Float
}

func resolveBottomBarSearchGeometrySpec(containerWidthDp: Float, itemCount: Int, minEdgePaddingDp: Float, searchEnabled: Bool, layoutMode: String) -> BottomBarSearchGeometrySpec {
    let width = max(containerWidthDp, 0)
    let edge = max(minEdgePaddingDp, 0)
    let items = max(itemCount, 1)
    let searchWidth: Float = searchEnabled ? min(max(width * 0.22, 44), 88) : 0
    let gap: Float = searchEnabled ? 8 : 0
    let dockWidth = max(width - edge * 2 - searchWidth - gap, 0)
    let dockHeight: Float = layoutMode == "COMPACT" ? 48 : 56
    let searchHeight: Float = searchEnabled ? dockHeight : 0
    return BottomBarSearchGeometrySpec(dockWidth: dockWidth, dockHeight: dockHeight, searchWidth: searchWidth, searchHeight: searchHeight, gap: gap, launchAdjustedGap: gap + 4, shellHeight: dockHeight, minimumIndicatorWidth: min(dockWidth / Float(items), dockWidth))
}

func resolveBottomBarSearchGapAnimationSnaps(reduceMotion: Bool) -> Bool { reduceMotion }