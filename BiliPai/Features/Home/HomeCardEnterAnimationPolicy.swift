import Foundation

/// 上游 HomeCardEnterAnimationPolicy.kt 的 Swift 对照：卡片挂载时进场动画门控与共享过渡协同。
enum HomeCardEnterAnimationPolicy {
    static func resolveEnabledAtMount(baseAnimationEnabled: Bool, isReturningFromDetail: Bool, isSwitchingCategory: Bool, isScrollInProgress: Bool = false) -> Bool {
        if !baseAnimationEnabled { return false }
        if isReturningFromDetail { return false }
        if isSwitchingCategory { return false }
        if isScrollInProgress { return false }
        return true
    }

    static func shouldCoordinateCardEnterWithSharedTransition(cardAnimationEnabled: Bool, cardTransitionEnabled: Bool) -> Bool {
        cardAnimationEnabled && cardTransitionEnabled
    }
}