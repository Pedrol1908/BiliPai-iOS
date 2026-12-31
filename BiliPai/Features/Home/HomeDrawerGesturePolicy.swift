import Foundation

/// 上游 HomeDrawerGesturePolicy.kt 的 Swift 对照：首页抽屉手势与首分页右滑打开。
enum HomeDrawerValue: Equatable {
    case closed, open
}

enum HomeDrawerGesturePolicy {
    static func shouldEnableHomeDrawerGestures(currentValue: HomeDrawerValue, targetValue: HomeDrawerValue) -> Bool {
        currentValue == .open || targetValue == .open
    }

    static func shouldAllowHomeFirstTabSwipeToOpenDrawer(isSwipeDrawerEnabled: Bool, isHomeDrawerAvailable: Bool, isTopLevelActive: Bool, currentPage: Int, isDrawerClosed: Bool, isSubscriptionArticleOpen: Bool = false) -> Bool {
        isSwipeDrawerEnabled && isHomeDrawerAvailable && isTopLevelActive && currentPage == 0 && isDrawerClosed && !isSubscriptionArticleOpen
    }
}
