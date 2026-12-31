import Foundation

/// 上游 ImagePreviewDecodePolicy.kt 的 Swift 对照：按预览目标/九宫格尺寸计算解码像素与 ARGB8888 字节数。
struct ImageDecodeSize: Equatable {
    let widthPx: Int
    let heightPx: Int
}

enum ImageDecodeTarget: Equatable {
    case fullscreenPreview, commentThumbnail, dynamicGridThumbnail, originalQuality
}

enum ImagePreviewDecodePolicy {
    private static let fullscreenPreviewMaxEdgePx = 4096
    private static let commentThumbnailMaxEdgePx = 1024
    private static let dynamicSingleMaxEdgePx = 1280
    private static let dynamicMultiMaxEdgePx = 768
    private static let originalQualityMaxEdgePx = 4608

    static func resolveImageDecodeSize(target: ImageDecodeTarget) -> ImageDecodeSize {
        let maxEdgePx: Int
        switch target {
        case .fullscreenPreview: maxEdgePx = fullscreenPreviewMaxEdgePx
        case .commentThumbnail: maxEdgePx = commentThumbnailMaxEdgePx
        case .dynamicGridThumbnail: maxEdgePx = dynamicSingleMaxEdgePx
        case .originalQuality: maxEdgePx = originalQualityMaxEdgePx
        }
        return ImageDecodeSize(widthPx: maxEdgePx, heightPx: maxEdgePx)
    }

    static func resolveDynamicGridDecodeSize(displayCount: Int, targetWidthPx: Int = 0, targetHeightPx: Int = 0) -> ImageDecodeSize {
        let maxEdgePx = displayCount <= 1 ? dynamicSingleMaxEdgePx : dynamicMultiMaxEdgePx
        if targetWidthPx <= 0 { return ImageDecodeSize(widthPx: maxEdgePx, heightPx: maxEdgePx) }
        let rawHeightPx = targetHeightPx > 0 ? targetHeightPx : targetWidthPx
        let longestEdge = max(targetWidthPx, rawHeightPx)
        if longestEdge <= maxEdgePx { return ImageDecodeSize(widthPx: targetWidthPx, heightPx: rawHeightPx) }
        let scale = Float(maxEdgePx) / Float(longestEdge)
        let widthPx = min(max(Int(Float(targetWidthPx) * scale), 1), maxEdgePx)
        let heightPx = min(max(Int(Float(rawHeightPx) * scale), 1), maxEdgePx)
        return ImageDecodeSize(widthPx: widthPx, heightPx: heightPx)
    }

    static func estimateArgb8888ByteCount(_ size: ImageDecodeSize) -> Int64 {
        Int64(size.widthPx) * Int64(size.heightPx) * 4
    }
}