import Foundation

/// 上游 ProfileBackgroundMotion.kt 的 Swift 对照：个人中心页头背景源高度/可见高度帧计算（页头按展开高度裁切并随滚动/下拉变化）。
struct ProfileBackgroundFrame: Equatable {
    let sourceHeight: Int
    let visibleHeight: Int
}

func resolveProfileBackgroundFrame(baseHeight: Float, pull: Float, scroll: Float, maxHeight: Int) -> ProfileBackgroundFrame {
    let maxHeightFloat = Float(max(maxHeight, 0))
    let source = min(max(baseHeight + pull, 0), maxHeightFloat)
    let visible = min(max(source - scroll, 0), maxHeightFloat)
    return ProfileBackgroundFrame(sourceHeight: Int(source.rounded()), visibleHeight: Int(visible.rounded()))
}