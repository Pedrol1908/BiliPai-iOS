import Foundation

/// 上游 DrawerMotionBudgetPolicy.kt 的 Swift 对照：抽屉开合运动预算与模糊开关。
enum DrawerMotionBudget: Equatable {
    case full, reduced
}

enum DrawerMotionBudgetPolicy {
    static func resolveBudget(isDrawerTransitionRunning: Bool) -> DrawerMotionBudget {
        isDrawerTransitionRunning ? .reduced : .full
    }

    static func shouldEnableBlur(blurActive: Bool, budget: DrawerMotionBudget) -> Bool {
        blurActive
    }

    static func shouldForceLowBlurBudget(budget: DrawerMotionBudget) -> Bool {
        false
    }
}
