import Foundation

/// 上游 home/HomeHeaderScrollConnection.kt 的 Swift 对照：首页头图滚动连接（下拉预滚动消费、头图展开/折叠、底栏隐藏类型与列表索引联动）。
struct HomeHeaderScrollConnectionSpec: Equatable {
    var consumesPreScroll: Bool
    var headerCollapsed: Bool
    var bottomBarHidden: Bool
    var consumedY: Float
    var listIndex: Int?
    var revealsHeaderOnReachTop: Bool
}

func resolveHomeHeaderScrollConnectionSpec(scrollY: Float, headerHeightPx: Float, atTop: Bool, hideType: String, componentMotionEnabled: Bool, reduceMotion: Bool) -> HomeHeaderScrollConnectionSpec {
    let header = max(headerHeightPx, 1)
    let y = max(scrollY, 0)
    let collapsed = y >= header * 0.5
    let hidden = hideType != "NEVER" && y > header * 0.25 && (componentMotionEnabled && !reduceMotion || hideType == "ALWAYS")
    return HomeHeaderScrollConnectionSpec(consumesPreScroll: y > 0 && !collapsed, headerCollapsed: collapsed, bottomBarHidden: hidden, consumedY: min(y, header), listIndex: nil, revealsHeaderOnReachTop: atTop)
}

func resolveHomeHeaderRevealConsumedY(deltaY: Float, currentCollapsePx: Float) -> Float {
    max(min(currentCollapsePx + deltaY, 0), -max(currentCollapsePx, 0))
}

func shouldHandleHomeVerticalPreScroll(isNestedScrollVertical: Bool, deltaY: Float) -> Bool { isNestedScrollVertical && deltaY != 0 }