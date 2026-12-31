import Foundation
import CoreGraphics

/// 上游 HomeTopTabRevealPolicy.kt 的 Swift 对照：首页顶部分类/搜索栏有效高度。
enum HomeTopTabRevealPolicy {
    static func resolveEffectiveTabRowHeight(hideTopTabs: Bool, defaultTabRowHeight: CGFloat) -> CGFloat {
        hideTopTabs ? 0 : defaultTabRowHeight
    }

    static func resolveEffectiveTopChromeHeight(hideTopTabs: Bool, useUnifiedPanel: Bool, searchBarHeight: CGFloat, tabRowHeight: CGFloat, unifiedPanelInnerPadding: CGFloat, searchToTabsSpacing: CGFloat) -> CGFloat {
        if hideTopTabs {
            return useUnifiedPanel ? searchBarHeight + unifiedPanelInnerPadding * 2 : searchBarHeight
        }
        if useUnifiedPanel {
            return searchBarHeight + tabRowHeight + unifiedPanelInnerPadding * 2 + searchToTabsSpacing
        }
        return searchBarHeight + searchToTabsSpacing + tabRowHeight
    }

    static func shouldAutoCollapseSearchRow() -> Bool { true }
    static func shouldCollapseTopTabsWithSearchRow() -> Bool { false }
}
