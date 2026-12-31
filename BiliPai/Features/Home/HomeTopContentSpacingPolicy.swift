import Foundation
import CoreGraphics

/// 上游 HomeTopContentSpacingPolicy.kt 的 Swift 对照：首页顶部搜索行指标、滚动距离与标签收紧量。
struct HomeTopSearchRowMetrics: Equatable { let height: CGFloat; let tabsSpacing: CGFloat }

enum HomeTopContentSpacingPolicy {
    static func resolveHomeTopSearchRowMetrics(configuredHeight: CGFloat, configuredTabsSpacing: CGFloat, bottomBarSearchEnabled: Bool, hideTopTabs: Bool, keepTopSearch: Bool = false) -> HomeTopSearchRowMetrics {
        let searchLivesInTopChrome = !bottomBarSearchEnabled || keepTopSearch
        if searchLivesInTopChrome { return HomeTopSearchRowMetrics(height: configuredHeight, tabsSpacing: configuredTabsSpacing) }
        if hideTopTabs { return HomeTopSearchRowMetrics(height: configuredHeight, tabsSpacing: 0) }
        return HomeTopSearchRowMetrics(height: 0, tabsSpacing: 0)
    }

    static func resolveHomeTopSearchScrollDistance(searchBarHeight: CGFloat, searchToTabsSpacing: CGFloat, extraSpacing: CGFloat, hideTopTabs: Bool) -> CGFloat {
        if searchBarHeight > 0 { return searchBarHeight + (hideTopTabs ? 0 : searchToTabsSpacing) + extraSpacing }
        return 0
    }

    static func resolveHomeTabsToContentTighteningDp(uiStyle: HomeUiStyle, liquidGlassEnabled: Bool) -> CGFloat {
        uiStyle == .material3 && !liquidGlassEnabled ? 12 : 0
    }
}