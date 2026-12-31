import Foundation

/// 上游 HomePullRefreshUiPolicy.kt 的 Swift 对照：下拉刷新距离/提示/指示器位置/内容偏移与截图样式动效参数。
enum AppPullRefreshIndicatorStyle: Equatable {
    case cupertino, materialScreenshotHandle
}

enum AppPullRefreshMotionStyle: Equatable {
    case cupertino
}

enum HomePullRefreshUiPolicy {
    static func resolveRequiredPullDistanceDp(thresholdDp: Float, dragMultiplier: Float) -> Float {
        if dragMultiplier <= 0 { return Float.infinity }
        return thresholdDp / dragMultiplier
    }

    static func shouldResetToTopOnRefreshStart(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int) -> Bool {
        firstVisibleItemIndex > 0 || firstVisibleItemScrollOffset > 0
    }

    static func shouldResetToTopAfterIncrementalRefresh(currentCategory: HomeCategory, newItemsCount: Int?, isRefreshing: Bool, firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int) -> Bool {
        if currentCategory != .recommend && currentCategory != .follow { return false }
        if (newItemsCount ?? 0) <= 0 || isRefreshing { return false }
        if currentCategory == .follow { return true }
        return shouldResetToTopOnRefreshStart(firstVisibleItemIndex: firstVisibleItemIndex, firstVisibleItemScrollOffset: firstVisibleItemScrollOffset)
    }

    static func shouldShowReleaseToRefreshHint(progress: Float, isRefreshing: Bool, isStateAnimating: Bool) -> Bool {
        if isRefreshing || progress < 1 { return false }
        return !isStateAnimating
    }

    static func resolvePullRefreshHintText(progress: Float, isRefreshing: Bool, isStateAnimating: Bool) -> String {
        if isRefreshing { return "正在刷新..." }
        if shouldShowReleaseToRefreshHint(progress: progress, isRefreshing: isRefreshing, isStateAnimating: isStateAnimating) { return "松手刷新" }
        if progress > 0 { return "下拉刷新..." }
        return ""
    }

    static func resolvePullIndicatorTranslationY(dragOffsetPx: Float, indicatorHeightPx: Float, minGapPx: Float, isRefreshing: Bool) -> Float {
        if isRefreshing { return 0 }
        if dragOffsetPx <= 0 { return -indicatorHeightPx }
        let centeredY = dragOffsetPx / 2 - indicatorHeightPx / 2
        let maxAllowedY = dragOffsetPx - indicatorHeightPx - minGapPx
        return min(centeredY, maxAllowedY)
    }

    static func resolvePullContentMaxOffsetDp(indicatorStyle: AppPullRefreshIndicatorStyle) -> Float {
        indicatorStyle == .materialScreenshotHandle ? 172 : 140
    }

    static func resolveMd3PullContentOffsetPx(distanceFraction: Float, indicatorThresholdPx: Float, gapPx: Float) -> Float {
        let distance = max(distanceFraction, 0)
        return distance * indicatorThresholdPx + min(distance, 1) * gapPx
    }

    static func resolveMd3ScreenshotPullOffsetFraction(distanceFraction: Float) -> Float {
        let clamped = min(max(distanceFraction, 0), 1.12)
        let resistance = 1 + 0.35 * clamped
        return clamped / resistance
    }

    static func resolvePullContentOffsetFraction(distanceFraction: Float, isRefreshing: Bool, motionStyle: AppPullRefreshMotionStyle = .cupertino, indicatorStyle: AppPullRefreshIndicatorStyle = .cupertino) -> Float {
        if isRefreshing { return 0 }
        if indicatorStyle == .materialScreenshotHandle { return resolveMd3ScreenshotPullOffsetFraction(distanceFraction: distanceFraction) }
        let clampedDistance = min(max(distanceFraction, 0), 2)
        return clampedDistance * 0.5
    }

    static func resolveStablePullContentOffsetFraction(distanceFraction: Float, isRefreshing: Bool, isStateAnimating: Bool, motionStyle: AppPullRefreshMotionStyle = .cupertino, indicatorStyle: AppPullRefreshIndicatorStyle = .cupertino) -> Float {
        let current = resolvePullContentOffsetFraction(distanceFraction: distanceFraction, isRefreshing: isRefreshing, motionStyle: motionStyle, indicatorStyle: indicatorStyle)
        if !isRefreshing && !isStateAnimating && distanceFraction <= 0 { return 0 }
        return current
    }

    static func shouldSnapPullOffsetToFinger(distanceFraction: Float, isRefreshing: Bool, isStateAnimating: Bool, indicatorStyle: AppPullRefreshIndicatorStyle = .cupertino) -> Bool {
        if isRefreshing { return false }
        if indicatorStyle == .materialScreenshotHandle { return distanceFraction > 0 }
        if isStateAnimating { return false }
        return distanceFraction > 0
    }

    static func resolveMd3ScreenshotRefreshIndicatorHeightDp(progress: Float, isRefreshing: Bool) -> Float {
        if isRefreshing { return 42 }
        let clamped = min(max(progress, 0), 1.35)
        return 44 + clamped * 26
    }

    static func resolveMd3ScreenshotRefreshIndicatorTotalHeightDp(indicatorHeightDp: Float, hasHintText: Bool) -> Float {
        let verticalPaddingDp: Float = 16
        let hintBlockDp: Float = hasHintText ? 30 : 0
        return max(0, indicatorHeightDp) + verticalPaddingDp + hintBlockDp
    }

    static func resolveMd3ScreenshotRefreshIndicatorTranslationY(dragOffsetPx: Float, indicatorTotalHeightPx: Float, minGapPx: Float) -> Float {
        if dragOffsetPx <= 0 || indicatorTotalHeightPx <= 0 { return 0 }
        let centeredInGap = (dragOffsetPx - indicatorTotalHeightPx) / 2
        let maxTop = max(dragOffsetPx - indicatorTotalHeightPx - minGapPx, 0)
        return min(max(centeredInGap, 0), maxTop)
    }
}