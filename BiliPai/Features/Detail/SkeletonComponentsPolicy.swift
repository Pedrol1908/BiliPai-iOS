import Foundation

/// 上游 video/ui/components/SkeletonComponents.kt 的 Swift 对照：骨架组件（头像圆/文本行/卡片块规格、扫光、深色自适应与清语义）。
struct SkeletonComponentsSpec: Equatable {
    var avatarDiameterDp: Float = 36
    var lineHeightDp: Float = 14
    var lineCornerRadiusDp: Float = 7
    var itemCount: Int
    var usesShimmer: Bool
    var clearsSemantics: Bool = true
    var adaptsToDarkLuminance: Bool = true
}

func resolveSkeletonComponentsSpec(itemCount: Int, isLoading: Bool) -> SkeletonComponentsSpec {
    let count = max(itemCount, 0)
    return SkeletonComponentsSpec(itemCount: count, usesShimmer: isLoading && count > 0)
}

func resolveSkeletonLineWidths(containerWidthDp: Float, lineCount: Int = 3) -> [Float] {
    let width = max(containerWidthDp, 0)
    if lineCount <= 0 { return [] }
    return (0..<lineCount).map { index in index == lineCount - 1 ? width * 0.62 : width }
}