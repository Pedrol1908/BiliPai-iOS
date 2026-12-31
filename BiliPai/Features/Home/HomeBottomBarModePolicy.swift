import Foundation

/// 上游 HomeBottomBarModePolicy.kt 的 Swift 对照：首页底栏基础可见性。
enum HomeBottomBarVisibilityMode: Equatable {
    case scrollHide, alwaysVisible, alwaysHidden
}

enum HomeBottomBarModePolicy {
    static func resolveBaseVisibility(useSideNavigation: Bool, mode: HomeBottomBarVisibilityMode) -> Bool? {
        if useSideNavigation { return false }
        switch mode {
        case .scrollHide: return nil
        case .alwaysVisible: return true
        case .alwaysHidden: return false
        }
    }
}
