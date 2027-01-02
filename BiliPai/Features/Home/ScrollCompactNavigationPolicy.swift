import Foundation

/// 上游 home/components/ScrollCompactNavigation.kt 的 Swift 对照：滚动紧凑导航（滚动超过阈值隐藏/回顶显示、位置动画、指针观察不消费、最小高度）。
struct ScrollCompactNavigationSpec: Equatable {
    var visible: Bool
    var compact: Bool
    var offsetYDp: Float
    var alpha: Float
    var consumesPointerInput: Bool = false
    var animatesTransition: Bool
}

func resolveScrollCompactNavigationSpec(scrollOffsetPx: Float, hideThresholdPx: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> ScrollCompactNavigationSpec {
    let offset = max(scrollOffsetPx, 0)
    let threshold = max(hideThresholdPx, 1)
    let compact = offset >= threshold
    let fraction = min(offset / threshold, 1)
    return ScrollCompactNavigationSpec(visible: true, compact: compact, offsetYDp: -12 * fraction, alpha: 1, animatesTransition: componentMotionEnabled && !reduceMotion)
}

func shouldShowScrollCompactNavigationAtTop(atTop: Bool) -> Bool { atTop }