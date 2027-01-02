import Foundation

/// 上游 home/HomeHeroCarouselDrawerGesture.kt 的 Swift 对照：首页头图轮播抽屉手势（RTL 反向、开启距离 touchSlop + 16dp、主 pass 首 down 检测）。
struct HomeHeroCarouselDrawerGestureSpec: Equatable {
    var enabled: Bool
    var backwardSign: Float
    var startDistancePx: Float
    var usesInitialPointerPass: Bool = true
    var usesVerticalPriorityDirection: Bool = true
}

func resolveHomeHeroCarouselDrawerGestureSpec(onBackwardSwipeAvailable: Bool, isRtl: Bool, touchSlop: Float, density: Float) -> HomeHeroCarouselDrawerGestureSpec {
    HomeHeroCarouselDrawerGestureSpec(enabled: onBackwardSwipeAvailable, backwardSign: isRtl ? -1 : 1, startDistancePx: max(touchSlop, 0) + 16 * max(density, 0))
}

func shouldResolveHomeHeroDrawerDirectionAsVertical(dx: Float, dy: Float, horizontalLockSlop: Float) -> Bool {
    abs(dy) > abs(dx) && abs(dx) <= horizontalLockSlop
}

func resolveHomeHeroDrawerTriggered(isBackwardSwipe: Bool, accumulatedX: Float, backwardSign: Float, startDistancePx: Float) -> Bool {
    guard isBackwardSwipe else { return false }
    return accumulatedX * backwardSign >= startDistancePx
}