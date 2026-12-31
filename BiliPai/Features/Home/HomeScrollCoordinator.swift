import Foundation

/// 上游 HomeScrollCoordinator.kt 的 Swift 对照：首页顶栏折叠/回弹/嵌入式页顶部留白/预滚动分配与全局滚动偏移更新。
enum BottomBarVisibilityIntent: Equatable { case show, hide }
enum HomeBarHideType: Equatable { case sync, instant }
enum HomeHeaderCollapseMode: Equatable { case alwaysVisible, showAtTopOnly, showOnReverseScroll }

struct HomeScrollUpdate: Equatable {
    let headerOffsetPx: Float
    let bottomBarVisibilityIntent: BottomBarVisibilityIntent?
    let globalScrollOffset: Float?
    var shouldAnimateHeader: Bool = false
}

struct HomeHeaderSettleTransition: Equatable {
    let targetOffsetPx: Float
    let shouldAnimate: Bool
}

enum HomeScrollCoordinator {
    static func resolveHomeRecommendationHeaderCollapseMode(homeHeaderCollapseMode: HomeHeaderCollapseMode) -> HomeHeaderCollapseMode { homeHeaderCollapseMode }

    static func quantizeHomeHeaderOffset(offsetPx: Float, stepPx: Float) -> Float {
        if stepPx <= 0 { return offsetPx }
        return (offsetPx / stepPx).rounded() * stepPx
    }

    static func resolveHomeEmbeddedPageTopPaddingPx(expandedTopPaddingPx: Float, headerOffsetPx: Float, collapsedTabInsetPx: Float, minimumTopPaddingPx: Float) -> Float {
        max(expandedTopPaddingPx + headerOffsetPx - collapsedTabInsetPx, minimumTopPaddingPx)
    }

    static func shouldHandleHomeVerticalPreScroll(deltaX: Float, deltaY: Float, minimumVerticalDeltaPx: Float = 0.5) -> Bool {
        let absoluteDeltaY = abs(deltaY)
        if absoluteDeltaY < minimumVerticalDeltaPx { return false }
        return absoluteDeltaY >= abs(deltaX)
    }

    static func resolveHomeHeaderSettleTransition(currentHeaderOffsetPx: Float, targetHeaderOffsetPx: Float, animationThresholdPx: Float = 0.5) -> HomeHeaderSettleTransition {
        HomeHeaderSettleTransition(targetOffsetPx: targetHeaderOffsetPx, shouldAnimate: abs(currentHeaderOffsetPx - targetHeaderOffsetPx) > animationThresholdPx)
    }

    static func resolveHomeHeaderReleaseTarget(maxHeaderCollapsePx: Float, canRevealHeader: Bool, collapseMode: CommonListHeaderCollapseMode = .showAtTopOnly) -> Float {
        if maxHeaderCollapsePx <= 0 || canRevealHeader || collapseMode == .showOnReverseScroll { return 0 }
        return -maxHeaderCollapsePx
    }

    static func resolveHomeHeaderTransitionRunning(isFeedScrolling: Bool, isPagerScrolling: Bool, isHeaderSettleAnimating: Bool) -> Bool {
        isFeedScrolling || isPagerScrolling || isHeaderSettleAnimating
    }

    static func resolveHomeHeaderListIndex(displayedEntryIsSubscription: Bool, categoryFirstVisibleIndex: Int, subscriptionFirstVisibleIndex: Int) -> Int {
        displayedEntryIsSubscription ? subscriptionFirstVisibleIndex : categoryFirstVisibleIndex
    }

    static func canRevealHomeHeaderForList(firstVisibleItemIndex: Int, listMissing: Bool) -> Bool {
        listMissing || firstVisibleItemIndex == 0
    }

    static func resolveHomeHeaderRevealConsumedY(currentHeaderOffsetPx: Float, deltaY: Float, listAtTop: Bool, collapseEnabled: Bool) -> Float {
        if collapseEnabled && listAtTop && deltaY > 0 { return min(deltaY, max(-currentHeaderOffsetPx, 0)) }
        return 0
    }

    static func shouldExpandHomeHeaderForSettledPage(currentHeaderOffsetPx: Float, firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int) -> Bool {
        if currentHeaderOffsetPx >= 0 { return false }
        if firstVisibleItemIndex != 0 { return false }
        return firstVisibleItemScrollOffset == 0
    }

    static func resolveHomeHeaderOffsetForSettledPage(currentHeaderOffsetPx: Float, firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, maxHeaderCollapsePx: Float) -> Float {
        if maxHeaderCollapsePx <= 0 { return 0 }
        if firstVisibleItemIndex == 0 && firstVisibleItemScrollOffset == 0 { return min(max(currentHeaderOffsetPx, -maxHeaderCollapsePx), 0) }
        return -maxHeaderCollapsePx
    }

    static func reduceHomePreScroll(currentHeaderOffsetPx: Float, deltaY: Float, minHeaderOffsetPx: Float, canRevealHeader: Bool, collapseMode: CommonListHeaderCollapseMode = .showAtTopOnly, isHeaderCollapseEnabled: Bool, isBottomBarAutoHideEnabled: Bool, useSideNavigation: Bool, liquidGlassEnabled: Bool, currentGlobalScrollOffset: Float, bottomBarVisibilityThresholdPx: Float = 10, hideType: HomeBarHideType = .sync, instantDirectionThresholdPx: Float = 0.5, isHeaderRevealLocked: Bool = false, headerConsumedY: Float = 0, listAtTop: Bool? = nil, headerDeltaY: Float? = nil) -> HomeScrollUpdate {
        let listAtTopValue = listAtTop ?? canRevealHeader
        let headerDeltaYValue = headerDeltaY ?? deltaY
        let nextHeaderOffset: Float
        if !isHeaderCollapseEnabled { nextHeaderOffset = 0 }
        else if isHeaderRevealLocked { nextHeaderOffset = 0 }
        else if collapseMode == .showAtTopOnly && headerDeltaYValue > 0 && !listAtTopValue { nextHeaderOffset = minHeaderOffsetPx }
        else if collapseMode == .showAtTopOnly && !canRevealHeader { nextHeaderOffset = minHeaderOffsetPx }
        else if headerConsumedY > 0 { nextHeaderOffset = min(max(currentHeaderOffsetPx + headerConsumedY, minHeaderOffsetPx), 0) }
        else if headerDeltaYValue == 0 { nextHeaderOffset = min(max(currentHeaderOffsetPx, minHeaderOffsetPx), 0) }
        else if hideType == .instant && headerDeltaYValue <= -instantDirectionThresholdPx { nextHeaderOffset = minHeaderOffsetPx }
        else if hideType == .instant && headerDeltaYValue >= instantDirectionThresholdPx { nextHeaderOffset = 0 }
        else if hideType == .instant { nextHeaderOffset = min(max(currentHeaderOffsetPx, minHeaderOffsetPx), 0) }
        else { nextHeaderOffset = min(max(currentHeaderOffsetPx + headerDeltaYValue, minHeaderOffsetPx), 0) }

        let shouldAnimateHeader = hideType == .instant && !isHeaderRevealLocked && headerConsumedY == 0 && abs(nextHeaderOffset - currentHeaderOffsetPx) > 0.5
        let nextBottomBarIntent: BottomBarVisibilityIntent?
        if !isBottomBarAutoHideEnabled || useSideNavigation { nextBottomBarIntent = nil }
        else if deltaY <= -bottomBarVisibilityThresholdPx { nextBottomBarIntent = .hide }
        else if deltaY >= bottomBarVisibilityThresholdPx { nextBottomBarIntent = .show }
        else { nextBottomBarIntent = nil }

        let globalOffset = HomeScrollOffsetPolicy.resolveNextHomeGlobalScrollOffset(currentOffset: currentGlobalScrollOffset, scrollDeltaY: deltaY - headerConsumedY, liquidGlassEnabled: liquidGlassEnabled)
        return HomeScrollUpdate(headerOffsetPx: nextHeaderOffset, bottomBarVisibilityIntent: nextBottomBarIntent, globalScrollOffset: globalOffset, shouldAnimateHeader: shouldAnimateHeader)
    }
}