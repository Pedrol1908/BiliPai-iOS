import Foundation

/// 上游 video/screen/VideoContentDeferredLayout.kt 的 Swift 对照：滚动驱动的顶部留白/高度只在测量阶段读取，页面不重组；高度按父约束钳制并尊重最小/最大高度。
struct VideoContentDeferredLayoutResult: Equatable {
    var measuredHeight: Int
    var offsetY: Int
    var width: Int
}

func resolveVideoContentTopPaddingLayout(topPx: Float, measuredWidth: Int, measuredHeight: Int, minHeight: Int, maxHeight: Int) -> VideoContentDeferredLayoutResult {
    let top = max(Int(topPx.rounded()), 0)
    let height = max(min(measuredHeight + top, maxHeight), minHeight)
    return VideoContentDeferredLayoutResult(measuredHeight: height, offsetY: top, width: max(measuredWidth, 0))
}

func resolveVideoContentDeferredHeight(preferredPx: Float, minHeight: Int, maxHeight: Int) -> Int {
    let preferred = max(Int(preferredPx.rounded()), 0)
    return max(min(preferred, maxHeight), minHeight)
}

func shouldReadVideoContentTopPaddingDuringMeasurementOnly() -> Bool { true }