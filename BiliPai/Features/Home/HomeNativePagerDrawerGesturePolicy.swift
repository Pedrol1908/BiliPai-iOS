import Foundation

/// 上游 home/HomeNativePagerDrawerGesture.kt 的 Swift 对照：首页原生分页抽屉手势（垂直优先方向、横向锁定斜率、最小抛掷速度阈值、RTL 反向与释放判定）。
struct HomeNativePagerDrawerGestureSpec: Equatable {
    var enabled: Bool
    var backwardSign: Float
    var horizontalLockSlopPx: Float
    var minReleaseFlingVelocityPxPerSec: Float
    var prefersVerticalDirection: Bool
    var observesOnMainPass: Bool = true
}

func resolveHomeNativePagerDrawerGestureSpec(onBackwardSwipeAvailable: Bool, isRtl: Bool, touchSlop: Float, horizontalLockSlopMultiplier: Float, minFlingVelocityDp: Float, density: Float) -> HomeNativePagerDrawerGestureSpec {
    HomeNativePagerDrawerGestureSpec(enabled: onBackwardSwipeAvailable, backwardSign: isRtl ? -1 : 1, horizontalLockSlopPx: max(touchSlop, 0) * max(horizontalLockSlopMultiplier, 0), minReleaseFlingVelocityPxPerSec: max(minFlingVelocityDp, 0) * max(density, 0), prefersVerticalDirection: true)
}

func shouldReleaseHomeNativeDrawerGesture(velocityX: Float, draggedX: Float, minVelocity: Float, startDistance: Float) -> Bool {
    if abs(velocityX) >= max(minVelocity, 0) { return true }
    return abs(draggedX) >= max(startDistance, 0)
}

func resolveHomeNativePagerDirection(dx: Float, dy: Float, lockSlop: Float) -> String {
    if abs(dy) >= abs(dx) { return "VERTICAL" }
    if abs(dx) <= lockSlop { return "LOCKED" }
    return dx > 0 ? "FORWARD" : "BACKWARD"
}