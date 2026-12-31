import Foundation

/// 上游 ZoomableImageGesturePolicy.kt 的 Swift 对照：图片预览单指手势按轴锁定。
enum ZoomableImageGestureMode: Equatable { case undecided, horizontalPager, imageInteraction, verticalDismiss }

enum ZoomableImageGesturePolicy {
    static func resolveMode(isMultiTouch: Bool, scale: Float, panX: Float, panY: Float, verticalBias: Float = 1.08) -> ZoomableImageGestureMode {
        if isMultiTouch || scale > 1.01 { return .imageInteraction }
        let absX = abs(panX); let absY = abs(panY)
        if absY > absX * verticalBias { return .verticalDismiss }
        if absX > absY * verticalBias { return .horizontalPager }
        return .undecided
    }
}