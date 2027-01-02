import Foundation

/// 上游 video/screen/VideoDetailTopOverscrollZoom.kt 的 Swift 对照：顶部过度滚动缩放（仅顶部下拉生效、缩放 1..1.12、松手弹簧复位、阈值触感与顶部原点缩放）。
struct VideoDetailTopOverscrollZoomSpec: Equatable {
    var zoomScale: Float
    var progress: Float
    var triggersHapticThreshold: Bool
    var transformOrigin: String = "TOP_CENTER"
    var shouldSpringBack: Bool
}

func resolveVideoDetailTopOverscrollZoomSpec(overscrollPx: Float, thresholdPx: Float = 160, componentMotionEnabled: Bool) -> VideoDetailTopOverscrollZoomSpec {
    let overscroll = max(overscrollPx, 0)
    let threshold = max(thresholdPx, 1)
    let progress = min(overscroll / threshold, 1)
    let motionAllowed = componentMotionEnabled
    return VideoDetailTopOverscrollZoomSpec(zoomScale: 1 + (motionAllowed ? 0.12 * progress * progress : 0), progress: progress, triggersHapticThreshold: progress >= 1, shouldSpringBack: overscroll <= 0 && motionAllowed)
}

func shouldApplyVideoDetailOverscrollZoom(atTop: Bool, offsetPx: Float) -> Bool { atTop && offsetPx > 0 }