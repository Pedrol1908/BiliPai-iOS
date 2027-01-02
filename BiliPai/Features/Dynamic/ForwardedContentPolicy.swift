import Foundation

/// 上游 dynamic/components/ForwardedContent.kt 的 Swift 对照：转发内容图片预览（抽奖/图文取图列表、点击索引越界或空列表不打开、初始索引直传）。
struct ForwardedImagePreviewStateSpec: Equatable {
    var images: [String]
    var initialIndex: Int
}

func resolveForwardedImagePreviewState(images: [String], clickedIndex: Int) -> ForwardedImagePreviewStateSpec? {
    if images.isEmpty { return nil }
    if clickedIndex < 0 || clickedIndex >= images.count { return nil }
    return ForwardedImagePreviewStateSpec(images: images, initialIndex: clickedIndex)
}

func resolveForwardedOpusPreviewState(imageUrls: [String], clickedIndex: Int) -> ForwardedImagePreviewStateSpec? {
    resolveForwardedImagePreviewState(images: imageUrls, clickedIndex: clickedIndex)
}