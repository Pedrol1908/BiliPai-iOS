import Foundation

/// 上游 video/ui/components/RelatedVideoList.kt 的 Swift 对照：相关推荐列表按真实窗格宽度统一计算卡片布局（内容 padding 与行 padding 分别按像素取整）。
struct RelatedVideoCardLayoutSpec: Equatable {
    var availableCardWidthDp: Float
    var usesVerticalGrid: Bool = false
    var horizontalContentPaddingPx: Int = 0
    var cardHorizontalPaddingPx: Int = 0
}

func resolveRelatedVideoListCardLayout(viewportWidthPx: Float, horizontalContentPaddingPx: Int, cardHorizontalPaddingPx: Int, density: Float) -> RelatedVideoCardLayoutSpec {
    let safeDensity = max(density, 1)
    let safeContentPadding = max(horizontalContentPaddingPx, 0)
    let safeCardPadding = max(cardHorizontalPaddingPx, 0)
    let availablePx = max(viewportWidthPx - Float(safeContentPadding) - Float(safeCardPadding), 0)
    return RelatedVideoCardLayoutSpec(availableCardWidthDp: availablePx / safeDensity, usesVerticalGrid: false, horizontalContentPaddingPx: safeContentPadding, cardHorizontalPaddingPx: safeCardPadding)
}

func roundRelatedVideoPaddingToPx(_ paddingDp: Float, density: Float) -> Int {
    Int((max(paddingDp, 0) * max(density, 1)).rounded())
}

func shouldAnimateRelatedVideoRowHandoff(isCurrentPaneVisible: Bool, hasCardPresentation: Bool) -> Bool {
    isCurrentPaneVisible && hasCardPresentation
}