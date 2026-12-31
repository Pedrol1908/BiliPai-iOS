import Foundation

/// 上游 VideoDetailMotionBudgetPolicy.kt 的 Swift 对照：切 Tab/滚动时降低详情动效预算。
enum VideoDetailMotionBudget: Equatable {
    case full, reduced
}

enum VideoDetailMotionBudgetPolicy {
    static func resolveBudget(isTabSwitching: Bool, isContentScrolling: Bool) -> VideoDetailMotionBudget {
        isTabSwitching || isContentScrolling ? .reduced : .full
    }

    static func shouldAnimateLayout(budget: VideoDetailMotionBudget) -> Bool {
        budget == .full
    }
}