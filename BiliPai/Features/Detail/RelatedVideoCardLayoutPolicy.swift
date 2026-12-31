import Foundation

/// 上游 RelatedVideoCardLayoutPolicy.kt 的 Swift 对照：相关视频卡片横向/堆叠布局。
let relatedVideoHorizontalMinWidthDp = 320

enum RelatedVideoCardLayout: Equatable {
    case horizontal, stacked
}

enum RelatedVideoCardLayoutPolicy {
    static func resolve(availableWidthDp: Int) -> RelatedVideoCardLayout {
        availableWidthDp < relatedVideoHorizontalMinWidthDp ? .stacked : .horizontal
    }

    static func resolveList(viewportWidthPx: Int, horizontalContentPaddingPx: Int, cardHorizontalPaddingPx: Int, density: Float) -> RelatedVideoCardLayout {
        let cardWidthPx = max(viewportWidthPx - horizontalContentPaddingPx - 2 * cardHorizontalPaddingPx, 0)
        let density = max(density, 0.0001)
        return resolve(availableWidthDp: Int(Float(cardWidthPx) / density))
    }
}