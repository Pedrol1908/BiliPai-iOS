import Foundation
import CoreGraphics

/// 上游 SearchTabletLayoutPolicy.kt 的 Swift 对照：搜索宽屏内容宽度/网格列宽与分栏布局策略。
struct SearchLayoutPolicy: Equatable {
    let resultGridMinItemWidthDp: Int
    let resultGridSpacingDp: Int
    let resultHorizontalPaddingDp: Int
    let splitOuterPaddingDp: Int
    let splitInnerGapDp: Int
    let leftPaneWeight: Float
    let rightPaneWeight: Float
    let hotSearchColumns: Int
}

enum SearchTabletLayoutPolicy {
    static let maxContentWidth: CGFloat = 1440
    static let singleColumnResultMaxWidth: CGFloat = 720

    static func resolveSearchMaxContentWidth() -> CGFloat { maxContentWidth }
    static func resolveSearchSingleColumnResultMaxWidth() -> CGFloat { singleColumnResultMaxWidth }

    static func resolveSearchContentWidth(isExpandedScreen: Bool, widthDp: CGFloat) -> CGFloat {
        isExpandedScreen ? min(widthDp, resolveSearchMaxContentWidth()) : widthDp
    }

    static func resolveSearchVideoGridColumns(singleColumn: Bool, contentWidthDp: Int, minItemWidthDp: Int = 160, spacingDp: Int = 8, fixedColumnCount: Int = 0) -> Int {
        if singleColumn { return 1 }
        if fixedColumnCount > 0 { return fixedColumnCount }
        return max(Int((contentWidthDp + spacingDp) / max(minItemWidthDp + spacingDp, 1)), 1)
    }

    static func resolveSearchGridCardWidthDp(availableWidthDp: Float, minItemWidthDp: Float, horizontalPaddingDp: Float, spacingDp: Float, fixedColumnCount: Int? = nil) -> Float {
        let contentWidth = max(availableWidthDp - 2 * horizontalPaddingDp, 0)
        let columns = fixedColumnCount.map { max($0, 1) } ?? max(Int((contentWidth + spacingDp) / max(minItemWidthDp + spacingDp, 1)), 1)
        return max((contentWidth - spacingDp * Float(columns - 1)) / Float(columns), 0)
    }

    static func shouldUseSearchSplitLayout(widthDp: Int, heightSizeIsCompact: Bool = false, isTabletop: Bool = false) -> Bool {
        widthDp >= 840 && !heightSizeIsCompact && !isTabletop
    }

    static func resolveSearchLayoutPolicy(widthDp: Int) -> SearchLayoutPolicy {
        if widthDp >= 1600 { return SearchLayoutPolicy(resultGridMinItemWidthDp: 260, resultGridSpacingDp: 16, resultHorizontalPaddingDp: 24, splitOuterPaddingDp: 32, splitInnerGapDp: 16, leftPaneWeight: 1.15, rightPaneWeight: 0.85, hotSearchColumns: 4) }
        if widthDp >= 840 { return SearchLayoutPolicy(resultGridMinItemWidthDp: 220, resultGridSpacingDp: 12, resultHorizontalPaddingDp: 20, splitOuterPaddingDp: 24, splitInnerGapDp: 12, leftPaneWeight: 1.05, rightPaneWeight: 0.95, hotSearchColumns: 3) }
        if widthDp >= 600 { return SearchLayoutPolicy(resultGridMinItemWidthDp: 200, resultGridSpacingDp: 12, resultHorizontalPaddingDp: 16, splitOuterPaddingDp: 20, splitInnerGapDp: 12, leftPaneWeight: 1, rightPaneWeight: 1, hotSearchColumns: 2) }
        return SearchLayoutPolicy(resultGridMinItemWidthDp: 160, resultGridSpacingDp: 8, resultHorizontalPaddingDp: 8, splitOuterPaddingDp: 16, splitInnerGapDp: 8, leftPaneWeight: 1, rightPaneWeight: 1, hotSearchColumns: 2)
    }
}