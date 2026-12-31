import Foundation

/// 上游 DynamicBackToTopPolicy.kt 的 Swift 对照：动态页回到顶部/刷新动作与按钮显示条件。
enum DynamicScrollRequest: Equatable {
    case scrollToTop
    case scrollToTopOrRefresh
    case scrollToTopAndRefresh
}

struct DynamicScrollActionPlan: Equatable {
    let shouldScrollToTop: Bool
    let shouldRefresh: Bool
}

enum DynamicBackToTopPolicy {
    static func resolveScrollActionPlan(request: DynamicScrollRequest, isAtTop: Bool) -> DynamicScrollActionPlan {
        let shouldScrollToTop = !isAtTop
        let shouldRefresh: Bool
        switch request {
        case .scrollToTop: shouldRefresh = false
        case .scrollToTopOrRefresh: shouldRefresh = isAtTop
        case .scrollToTopAndRefresh: shouldRefresh = true
        }
        return DynamicScrollActionPlan(shouldScrollToTop: shouldScrollToTop, shouldRefresh: shouldRefresh)
    }

    static func shouldShowBackToTop(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int) -> Bool {
        if firstVisibleItemIndex > 1 { return true }
        if firstVisibleItemIndex == 1 { return true }
        return firstVisibleItemScrollOffset >= 600
    }
}
