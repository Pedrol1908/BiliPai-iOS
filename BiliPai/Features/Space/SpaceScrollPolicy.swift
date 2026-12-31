import Foundation

/// 上游 SpaceScrollPolicy.kt 的 Swift 对照：空间顶部吸顶条件、头部收尾进度与分页头部对齐。
protocol SpaceScrollableState {
    var firstVisibleItemIndex: Int { get }
    var firstVisibleItemScrollOffset: Int { get }
    func requestScrollToItem(_ index: Int, _ offset: Int)
}

enum SpaceScrollPolicy {
    static func shouldPinSpaceContentTabs(progressiveTopBlurEnabled: Bool, headerBlurEnabled: Bool = false, progressiveTopFadeEnabled: Bool = false) -> Bool {
        !progressiveTopBlurEnabled && !headerBlurEnabled && !progressiveTopFadeEnabled
    }

    static func shouldShowSpacePinnedTabs(tabsOffsetPx: Int?, beforeContentPaddingPx: Int, chromeBottomPx: Int, firstVisibleItemIndex: Int) -> Bool {
        if let tabsOffsetPx = tabsOffsetPx { return tabsOffsetPx + beforeContentPaddingPx <= chromeBottomPx }
        return firstVisibleItemIndex > 1
    }

    static func alignSpacePageHeader(source: SpaceScrollableState, target: SpaceScrollableState) {
        if source.firstVisibleItemIndex <= 1 {
            target.requestScrollToItem(source.firstVisibleItemIndex, source.firstVisibleItemScrollOffset)
        } else if target.firstVisibleItemIndex <= 1 {
            target.requestScrollToItem(1, 0)
        }
    }

    static func resolveSpaceHeaderClosingFraction(remainingHeightPx: Float, toolbarHeightPx: Float) -> Float {
        let toolbar = max(toolbarHeightPx, 1)
        return min(max(1 - remainingHeightPx / toolbar, 0), 1)
    }
}