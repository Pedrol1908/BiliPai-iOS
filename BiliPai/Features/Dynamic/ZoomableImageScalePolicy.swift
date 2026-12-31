import Foundation

/// 上游 ZoomableImageScalePolicy.kt 的 Swift 对照：缩放预览显示矩形、极限长宽比倍率上限与极端比例判定。
struct ZoomableImageScaleLimits: Equatable {
    let doubleTapScale: Float
    let maxScale: Float
}

enum ZoomableImageScalePolicy {
    private static let defaultDoubleTapScale: Float = 2.5
    private static let defaultMaxScale: Float = 5
    private static let extraDetailScale: Float = 2
    private static let extremeAspectRatio: Float = 3

    static func resolveZoomableImageLocalDisplayRect(imageSize: CGSize, containerSize: CGSize, scale: Float = 1, offsetX: Float = 0, offsetY: Float = 0) -> CGRect? {
        if imageSize.width <= 0 || imageSize.height <= 0 || containerSize.width <= 0 || containerSize.height <= 0 { return nil }
        let fitScale = min(containerSize.width / imageSize.width, containerSize.height / imageSize.height)
        let width = imageSize.width * fitScale * CGFloat(scale)
        let height = imageSize.height * fitScale * CGFloat(scale)
        let centerX = containerSize.width / 2 + CGFloat(offsetX)
        let centerY = containerSize.height / 2 + CGFloat(offsetY)
        return CGRect(x: centerX - width / 2, y: centerY - height / 2, width: width, height: height)
    }

    static func resolveZoomableImageScaleLimits(imageWidth: Int, imageHeight: Int, containerWidth: Int, containerHeight: Int) -> ZoomableImageScaleLimits {
        if imageWidth <= 0 || imageHeight <= 0 || containerWidth <= 0 || containerHeight <= 0 {
            return ZoomableImageScaleLimits(doubleTapScale: defaultDoubleTapScale, maxScale: defaultMaxScale)
        }
        let fitScale = min(CGFloat(containerWidth) / CGFloat(imageWidth), CGFloat(containerHeight) / CGFloat(imageHeight))
        let fillViewportScale = max(CGFloat(containerWidth) / (CGFloat(imageWidth) * fitScale), CGFloat(containerHeight) / (CGFloat(imageHeight) * fitScale))
        return ZoomableImageScaleLimits(
            doubleTapScale: Float(max(CGFloat(defaultDoubleTapScale), fillViewportScale)),
            maxScale: Float(max(CGFloat(defaultMaxScale), fillViewportScale * CGFloat(extraDetailScale)))
        )
    }

    static func isExtremeAspectRatio(imageWidth: Int, imageHeight: Int) -> Bool {
        if imageWidth <= 0 || imageHeight <= 0 { return false }
        let ratio = max(Float(imageWidth) / Float(imageHeight), Float(imageHeight) / Float(imageWidth))
        return ratio > extremeAspectRatio
    }
}