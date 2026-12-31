import Foundation

/// 上游 LiveHomeCategoryIndicatorPolicy.kt 的 Swift 对照：直播首页分区指示器规格与跟随滚动目标。
struct CompactCapsuleChromeSpec: Equatable { let primaryHeightDp: Int }
struct LiveCategorySegmentedControlSpec: Equatable {
    let itemWidthDp: Int?
    let heightDp: Int
    let indicatorHeightDp: Int
    let labelFontSizeSp: Int
    let containerHorizontalPaddingDp: Int
    let containerVerticalPaddingDp: Int
    let edgeBufferDp: Int
}

enum LiveHomeCategoryIndicatorPolicy {
    static func resolveSelectedIndex(selectedAreaId: Int, areaIds: [Int]) -> Int {
        if selectedAreaId == 0 { return 0 }
        guard let index = areaIds.firstIndex(of: selectedAreaId) else { return 0 }
        return index + 1
    }

    static func resolveHomeCategorySegmentedControlSpec(compactChrome: CompactCapsuleChromeSpec) -> LiveCategorySegmentedControlSpec {
        LiveCategorySegmentedControlSpec(itemWidthDp: 82, heightDp: compactChrome.primaryHeightDp, indicatorHeightDp: max(Int((Float(compactChrome.primaryHeightDp) * 0.8).rounded()), 1), labelFontSizeSp: 14, containerHorizontalPaddingDp: 4, containerVerticalPaddingDp: 4, edgeBufferDp: 20)
    }

    static func resolveFollowScrollTarget(indicatorPosition: Float, itemWidthPx: Float, itemCount: Int, viewportWidthPx: Float, currentScrollPx: Float, maxScrollPx: Float, edgeBufferPx: Float) -> Int {
        if itemWidthPx <= 0 || itemCount <= 0 || viewportWidthPx <= 0 || maxScrollPx <= 0 {
            return min(max(Int(currentScrollPx), 0), max(Int(maxScrollPx), 0))
        }
        let clamped = min(max(indicatorPosition, 0), Float(itemCount - 1))
        let itemStart = clamped * itemWidthPx
        let itemEnd = itemStart + itemWidthPx
        let viewportEnd = currentScrollPx + viewportWidthPx
        let raw: Float
        if itemStart - edgeBufferPx < currentScrollPx { raw = itemStart - edgeBufferPx }
        else if itemEnd + edgeBufferPx > viewportEnd { raw = itemEnd + edgeBufferPx - viewportWidthPx }
        else { raw = currentScrollPx }
        return min(max(Int(raw), 0), Int(maxScrollPx))
    }

    static func resolveAreaParentSegmentedControlSpec(compactChrome: CompactCapsuleChromeSpec) -> LiveCategorySegmentedControlSpec {
        LiveCategorySegmentedControlSpec(itemWidthDp: 112, heightDp: compactChrome.primaryHeightDp, indicatorHeightDp: max(Int((Float(compactChrome.primaryHeightDp) * 0.8).rounded()), 1), labelFontSizeSp: 16, containerHorizontalPaddingDp: 4, containerVerticalPaddingDp: 4, edgeBufferDp: 20)
    }
}