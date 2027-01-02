import Foundation

/// 上游 home/components/HomeInteractionMotionBudgetPolicy.kt 的 Swift 对照：交互动效预算、顶栏视口同步、指示条位置与弹性下划线。
let HOME_HEADER_SECONDARY_BLUR_RESTORE_DELAY_MS: Int64 = 120
let MD3_TOP_TAB_INDICATOR_DURATION_MILLIS = 250

enum HomeInteractionMotionBudget: Equatable {
    case full, reduced
}

struct TopTabScrollTarget: Equatable {
    var firstVisibleItemIndex: Int
    var firstVisibleItemScrollOffsetPx: Int
}

struct Md3TopTabUnderlineBounds: Equatable {
    var translationXPx: Float
    var widthPx: Float
}

struct Md3TopTabTargetBounds: Equatable {
    var leftPx: Float
    var rightPx: Float
}

func resolveHomeTopTabViewportSyncEnabled(currentTabHeightDp: Float, tabAlpha: Float, tabContentAlpha: Float, minVisibleHeightDp: Float = 1, minVisibleAlpha: Float = 0.01) -> Bool {
    currentTabHeightDp > minVisibleHeightDp && tabAlpha > minVisibleAlpha && tabContentAlpha > minVisibleAlpha
}

func resolveHomeInteractionMotionBudget(isPagerScrolling: Bool, isProgrammaticPageSwitchInProgress: Bool, isFeedScrolling: Bool) -> HomeInteractionMotionBudget {
    (isPagerScrolling || isProgrammaticPageSwitchInProgress || isFeedScrolling) ? .reduced : .full
}

func shouldAnimateTopTabAutoScroll(selectedIndex: Int, firstVisibleIndex: Int, lastVisibleIndex: Int, budget: HomeInteractionMotionBudget) -> Bool {
    if firstVisibleIndex > lastVisibleIndex { return true }
    let isTargetOutsideViewport = selectedIndex < firstVisibleIndex || selectedIndex > lastVisibleIndex
    if budget == .reduced { return isTargetOutsideViewport }
    return isTargetOutsideViewport
}

func shouldSyncHomeTopTabViewport(pagerIsScrolling: Bool, targetIsOutsideViewport: Bool) -> Bool {
    !pagerIsScrolling || targetIsOutsideViewport
}

func resolveTopTabViewportAnchorIndex(selectedIndex: Int, pagerCurrentPage: Int?, pagerTargetPage: Int?, pagerIsScrolling: Bool) -> Int {
    if !pagerIsScrolling { return pagerCurrentPage ?? selectedIndex }
    return pagerTargetPage ?? pagerCurrentPage ?? selectedIndex
}

func resolveTopTabPagerPosition(selectedIndex: Int, pagerCurrentPage: Int?, pagerTargetPage: Int?, pagerCurrentPageOffsetFraction: Float?, pagerIsScrolling: Bool) -> Float {
    if !pagerIsScrolling { return Float(pagerCurrentPage ?? selectedIndex) }
    guard let currentPage = pagerCurrentPage else { return Float(selectedIndex) }
    let offsetFraction = pagerCurrentPageOffsetFraction ?? 0
    // 手势打断程序动画时 targetPage 可能仍指向旧目标；只跟随实时 offset。
    return Float(currentPage) + offsetFraction
}

func resolveTopTabIndicatorRenderPosition(selectedIndex: Int, pagerCurrentPage: Int?, pagerTargetPage: Int?, pagerCurrentPageOffsetFraction: Float?, pagerIsScrolling: Bool) -> Float {
    resolveTopTabPagerPosition(selectedIndex: selectedIndex, pagerCurrentPage: pagerCurrentPage, pagerTargetPage: pagerTargetPage, pagerCurrentPageOffsetFraction: pagerCurrentPageOffsetFraction, pagerIsScrolling: pagerIsScrolling)
}

func resolveTopTabSelectedContentPosition(selectedIndex: Int, pagerCurrentPage: Int?, pagerTargetPage: Int?, pagerCurrentPageOffsetFraction: Float?, pagerIsScrolling: Bool) -> Float {
    resolveTopTabPagerPosition(selectedIndex: selectedIndex, pagerCurrentPage: pagerCurrentPage, pagerTargetPage: pagerTargetPage, pagerCurrentPageOffsetFraction: pagerCurrentPageOffsetFraction, pagerIsScrolling: pagerIsScrolling)
}

func resolveTopTabFollowScrollTarget(indicatorPosition: Float, itemWidthPx: Float, itemCount: Int, viewportWidthPx: Float, currentFirstVisibleItemIndex: Int, currentFirstVisibleItemScrollOffsetPx: Int, maxScrollPx: Float, edgeBufferPx: Float) -> TopTabScrollTarget {
    let currentTarget = TopTabScrollTarget(firstVisibleItemIndex: max(currentFirstVisibleItemIndex, 0), firstVisibleItemScrollOffsetPx: max(currentFirstVisibleItemScrollOffsetPx, 0))
    if itemWidthPx <= 0 || itemCount <= 0 || viewportWidthPx <= 0 || maxScrollPx <= 0 { return currentTarget }
    let clampedPosition = min(max(indicatorPosition, 0), Float(itemCount - 1))
    let selectedItemIndex = min(max(Int(clampedPosition.rounded()), 0), itemCount - 1)
    let usableViewportWidthPx = max(viewportWidthPx - max(edgeBufferPx, 0) * 2, itemWidthPx)
    let visibleSlots = max(Int(usableViewportWidthPx / itemWidthPx), 1)
    let centerSlotIndex = max(visibleSlots / 2, 0)
    let maxFirstVisibleByCount = max(itemCount - visibleSlots, 0)
    let maxFirstVisibleByScroll = max(Int(maxScrollPx / itemWidthPx), 0)
    let maxFirstVisibleIndex = min(maxFirstVisibleByCount, maxFirstVisibleByScroll)
    let targetIndex = min(max(selectedItemIndex - centerSlotIndex, 0), maxFirstVisibleIndex)
    return TopTabScrollTarget(firstVisibleItemIndex: targetIndex, firstVisibleItemScrollOffsetPx: 0)
}

func resolveMd3TopTabViewportPosition(visibleIndices: [Int], absolutePagerPosition: Float) -> Float {
    if visibleIndices.isEmpty { return 0 }
    if visibleIndices.count == 1 { return 0 }
    let firstIndex = Float(visibleIndices.first!)
    let lastIndex = Float(visibleIndices.last!)
    if absolutePagerPosition <= firstIndex { return 0 }
    if absolutePagerPosition >= lastIndex { return Float(visibleIndices.count - 1) }
    for slotIndex in 0..<(visibleIndices.count - 1) {
        let start = Float(visibleIndices[slotIndex])
        let end = Float(visibleIndices[slotIndex + 1])
        if absolutePagerPosition >= start && absolutePagerPosition <= end {
            let span = max(end - start, 0.0001)
            return Float(slotIndex) + (absolutePagerPosition - start) / span
        }
    }
    let last = visibleIndices.lastIndex(where: { Float($0) <= absolutePagerPosition }) ?? 0
    return Float(max(last, 0))
}

func resolveMd3TopTabIndicatorTranslationPx(absolutePagerPosition: Float, itemWidthPx: Float, rowScrollOffsetPx: Float, indicatorWidthPx: Float, contentPaddingPx: Float = 0) -> Float {
    if itemWidthPx <= 0 || indicatorWidthPx <= 0 { return contentPaddingPx }
    let indicatorCenterPx = contentPaddingPx + (absolutePagerPosition * itemWidthPx) + (itemWidthPx / 2)
    return indicatorCenterPx - rowScrollOffsetPx - (indicatorWidthPx / 2)
}

/// PiliPlus 风格弹性下划线：跨 Tab 边界时下划线临时横跨旧/新 Tab 中心再收回静止宽度。
func resolveMd3TopTabUnderlineBounds(absolutePagerPosition: Float, itemWidthPx: Float, rowScrollOffsetPx: Float, indicatorWidthPx: Float, contentPaddingPx: Float = 0) -> Md3TopTabUnderlineBounds {
    let restingLeft = resolveMd3TopTabIndicatorTranslationPx(absolutePagerPosition: absolutePagerPosition, itemWidthPx: itemWidthPx, rowScrollOffsetPx: rowScrollOffsetPx, indicatorWidthPx: indicatorWidthPx, contentPaddingPx: contentPaddingPx)
    if itemWidthPx <= 0 || indicatorWidthPx <= 0 { return Md3TopTabUnderlineBounds(translationXPx: restingLeft, widthPx: max(indicatorWidthPx, 0)) }
    let transitionFraction = min(max(absolutePagerPosition - floor(absolutePagerPosition), 0), 1)
    let trailingEdgeProgress = 1 - cos(transitionFraction * Float.pi / 2)
    let leadingEdgeProgress = sin(transitionFraction * Float.pi / 2)
    let startTranslation = resolveMd3TopTabIndicatorTranslationPx(absolutePagerPosition: floor(absolutePagerPosition), itemWidthPx: itemWidthPx, rowScrollOffsetPx: rowScrollOffsetPx, indicatorWidthPx: indicatorWidthPx, contentPaddingPx: contentPaddingPx)
    let stretchedWidth = indicatorWidthPx + itemWidthPx * (leadingEdgeProgress - trailingEdgeProgress)
    return Md3TopTabUnderlineBounds(translationXPx: startTranslation + itemWidthPx * trailingEdgeProgress, widthPx: stretchedWidth)
}

func resolveIosTopTabCapsuleTranslationPx(absolutePagerPosition: Float, itemWidthPx: Float, rowScrollOffsetPx: Float, contentPaddingPx: Float = 0) -> Float {
    if itemWidthPx <= 0 { return contentPaddingPx }
    return contentPaddingPx + max(absolutePagerPosition, 0) * itemWidthPx - rowScrollOffsetPx
}

func resolveIosTopTabCapsuleTargetTranslationPx(measuredSelectedItemLeftPx: Float?, absolutePagerPosition: Float, itemWidthPx: Float, rowScrollOffsetPx: Float, contentPaddingPx: Float = 0, followPagerPosition: Bool = false) -> Float {
    if !followPagerPosition, let measuredLeft = measuredSelectedItemLeftPx, !measuredLeft.isNaN { return measuredLeft }
    return resolveIosTopTabCapsuleTranslationPx(absolutePagerPosition: absolutePagerPosition, itemWidthPx: itemWidthPx, rowScrollOffsetPx: rowScrollOffsetPx, contentPaddingPx: contentPaddingPx)
}

func shouldAnimateIosTopTabCapsule(pagerIsDragging: Bool, pagerIsScrolling: Bool) -> Bool {
    !pagerIsDragging && !pagerIsScrolling
}

func shouldDrawLightweightTopTabItemContainer(presentation: AppTopTabPresentation, skinPlainStyle: Bool, hasSkinStickerIcon: Bool) -> Bool {
    if skinPlainStyle || hasSkinStickerIcon { return true }
    switch presentation {
    case .movingCapsule, .tonalCapsule: return false
    case .materialUnderline: return true
    }
}

func shouldUseLightweightTopTabItemClickIndication(presentation: AppTopTabPresentation, skinPlainStyle: Bool, usesCapsuleIndicator: Bool) -> Bool {
    if skinPlainStyle { return true }
    if usesCapsuleIndicator { return false }
    return presentation == .materialUnderline
}

func shouldAnimateMd3TopTabUnderline(pagerIsDragging: Bool, topTabIndicatorOwnsPosition: Bool, pagerDrivesIndicator: Bool = false) -> Bool {
    !pagerDrivesIndicator && !pagerIsDragging && !topTabIndicatorOwnsPosition
}

func resolveMd3TopTabTargetBounds(targetIndex: Int, itemWidthPx: Float, indicatorWidthPx: Float, contentPaddingPx: Float = 0) -> Md3TopTabTargetBounds {
    if itemWidthPx <= 0 || indicatorWidthPx <= 0 { return Md3TopTabTargetBounds(leftPx: contentPaddingPx, rightPx: contentPaddingPx) }
    let centerPx = contentPaddingPx + (Float(targetIndex) * itemWidthPx) + (itemWidthPx / 2)
    let halfW = indicatorWidthPx / 2
    return Md3TopTabTargetBounds(leftPx: centerPx - halfW, rightPx: centerPx + halfW)
}

func resolveMd3TopTabUnderlineTapBounds(animatedLeftPx: Float, animatedRightPx: Float, rowScrollOffsetPx: Float) -> Md3TopTabUnderlineBounds {
    Md3TopTabUnderlineBounds(translationXPx: animatedLeftPx - rowScrollOffsetPx, widthPx: max(animatedRightPx - animatedLeftPx, 0))
}

func resolveMd3TopTabTapContentPosition(animatedLeftPx: Float, animatedRightPx: Float, itemWidthPx: Float, contentPaddingPx: Float, fallbackIndex: Int, categoryCount: Int) -> Float {
    if itemWidthPx <= 0 || categoryCount <= 0 { return Float(fallbackIndex) }
    let centerPx = (animatedLeftPx + animatedRightPx) / 2
    let position = (centerPx - contentPaddingPx - itemWidthPx / 2) / itemWidthPx
    return min(max(position, 0), Float(categoryCount - 1))
}