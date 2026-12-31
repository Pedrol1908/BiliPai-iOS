import Foundation

/// 上游 ZoomableImageMotionPolicy.kt 的 Swift 对照：缩放图片平移边界、位置钳制与边缘甩动速度。
enum ZoomableImageMotionPolicy {
    static func resolveZoomableImagePanBounds(imageSize: CGSize, containerSize: CGSize, scale: CGFloat) -> CGPoint {
        if imageSize.width <= 0 || imageSize.height <= 0 || containerSize.width <= 0 || containerSize.height <= 0 { return .zero }
        let fitScale = min(containerSize.width / imageSize.width, containerSize.height / imageSize.height)
        return CGPoint(
            x: max(0, (imageSize.width * fitScale * scale - containerSize.width) / 2),
            y: max(0, (imageSize.height * fitScale * scale - containerSize.height) / 2)
        )
    }

    static func clampZoomableImageOffset(offset: CGPoint, bounds: CGPoint) -> CGPoint {
        CGPoint(x: min(max(offset.x, -bounds.x), bounds.x), y: min(max(offset.y, -bounds.y), bounds.y))
    }

    static func resolveZoomableImageFlingVelocity(velocity: CGPoint, offset: CGPoint, bounds: CGPoint, density: CGFloat) -> CGPoint {
        func axis(_ speed: CGFloat, _ position: CGFloat, _ bound: CGFloat) -> CGFloat {
            if !speed.isFinite || bound <= 0 || (position >= bound && speed > 0) || (position <= -bound && speed < 0) || abs(speed) < 60 * density { return 0 }
            return min(max(speed, -4000 * density), 4000 * density)
        }
        return CGPoint(x: axis(velocity.x, offset.x, bounds.x), y: axis(velocity.y, offset.y, bounds.y))
    }
}