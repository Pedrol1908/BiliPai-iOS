import Foundation

/// 上游 home/components/HomeTopTabChrome.kt 的 Swift 对照：首页顶部标签栏（标签列表、选中态、指示器、角标与宽度上限、滚动与对比度）。
struct HomeTopTabChromeSpec: Equatable {
    var tabs: [String]
    var selectedIndex: Int
    var indicatorIndex: Int
    var tabMaxWidthDp: Float = 96
    var showsBadges: Bool
    var scrollable: Bool
}

func resolveHomeTopTabChromeSpec(tabs: [String], selectedIndex: Int, badgeCounts: [Int], isCompact: Bool) -> HomeTopTabChromeSpec {
    let count = tabs.count
    let selected = count > 0 ? min(max(selectedIndex, 0), count - 1) : 0
    return HomeTopTabChromeSpec(tabs: tabs, selectedIndex: selected, indicatorIndex: selected, showsBadges: badgeCounts.contains { $0 > 0 }, scrollable: tabs.count > 5 && !isCompact)
}

func resolveHomeTopTabIndicatorFraction(selectedIndex: Int, tabCount: Int) -> Float {
    guard tabCount > 0 else { return 0 }
    return (Float(min(max(selectedIndex, 0), tabCount - 1)) + 0.5) / Float(tabCount)
}