import Foundation

/// 上游 dynamic/components/ImagePreviewThumbnailScrubber.kt 的 Swift 对照：图片预览缩略图拖动条（缩略图列表、当前索引随机拖动更新、选中描边、触感与自动滚动定位）。
struct ImagePreviewThumbnailScrubberSpec: Equatable {
    var thumbnailCount: Int
    var currentIndex: Int
    var isScrubbing: Bool
    var selectedThumbnailBorder: Bool = true
    var triggersHapticOnChange: Bool
    var autoScrollsToCurrent: Bool = true
}

func resolveImagePreviewThumbnailScrubberSpec(thumbnailCount: Int, currentIndex: Int, isScrubbing: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> ImagePreviewThumbnailScrubberSpec {
    let count = max(thumbnailCount, 0)
    return ImagePreviewThumbnailScrubberSpec(thumbnailCount: count, currentIndex: count > 0 ? min(max(currentIndex, 0), count - 1) : 0, isScrubbing: isScrubbing, triggersHapticOnChange: componentMotionEnabled && !reduceMotion)
}

func resolveImagePreviewIndexForScrub(xFraction: Float, thumbnailCount: Int) -> Int {
    guard thumbnailCount > 0 else { return 0 }
    let clamped = min(max(xFraction, 0), 0.9999)
    return min(Int(clamped * Float(thumbnailCount)), thumbnailCount - 1)
}