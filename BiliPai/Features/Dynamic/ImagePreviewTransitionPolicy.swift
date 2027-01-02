import Foundation

/// 上游 dynamic/components/ImagePreviewTransitionPolicy.kt 的 Swift 对照：图片预览转场（260ms 打开/180ms 取消恢复、0.96 起始缩放、18% 竖滑关闭、1250px/s 快挥与 900 反向回弹、±3000 速度钳制、2px 模糊量子）。
let IMAGE_PREVIEW_OPEN_DURATION_MS = 260
let IMAGE_PREVIEW_CANCEL_RECOVER_DURATION_MS = 180
let IMAGE_PREVIEW_VERTICAL_DISMISS_FRACTION: Float = 0.18
let IMAGE_PREVIEW_VERTICAL_DISMISS_FLICK_MIN_OFFSET_PX: Float = 40
let IMAGE_PREVIEW_VERTICAL_DISMISS_FLICK_VELOCITY_PX: Float = 1250
let IMAGE_PREVIEW_VERTICAL_SNAP_BACK_OPPOSITE_VELOCITY_PX: Float = 900
let IMAGE_PREVIEW_BLUR_QUANTUM_PX: Float = 2
let IMAGE_PREVIEW_FALLBACK_START_SCALE: Float = 0.96

struct ImagePreviewTransitionFrameSpec: Equatable {
    var layoutProgress: Float
    var visualProgress: Float
    var cornerRadiusDp: Float
    var fallbackScale: Float
}

func lerpImagePreview(_ from: Float, _ to: Float, _ t: Float) -> Float { from + (to - from) * t }

func resolveImagePreviewPresentedCornerRadiusDp(visualProgress: Float, verticalDragProgress: Float, hasSourceRect: Bool, sourceCornerRadiusDp: Float, openCornerRadiusDp: Float = 0) -> Float {
    if !hasSourceRect { return max(openCornerRadiusDp, 0) }
    let source = max(sourceCornerRadiusDp, 0)
    let open = max(openCornerRadiusDp, 0)
    let morphCorner = lerpImagePreview(source, open, min(max(visualProgress, 0), 1))
    let dragCorner = lerpImagePreview(open, source, min(max(verticalDragProgress, 0), 1))
    return max(morphCorner, dragCorner)
}

func resolveImagePreviewTransitionFrame(rawProgress: Float, hasSourceRect: Bool, sourceCornerRadiusDp: Float) -> ImagePreviewTransitionFrameSpec {
    let layoutProgress = min(max(rawProgress, 0), 1)
    let visualProgress = min(max(rawProgress, 0), 1)
    return ImagePreviewTransitionFrameSpec(layoutProgress: layoutProgress, visualProgress: visualProgress, cornerRadiusDp: resolveImagePreviewPresentedCornerRadiusDp(visualProgress: visualProgress, verticalDragProgress: 0, hasSourceRect: hasSourceRect, sourceCornerRadiusDp: sourceCornerRadiusDp), fallbackScale: lerpImagePreview(IMAGE_PREVIEW_FALLBACK_START_SCALE, 1, visualProgress))
}

func clampImagePreviewDismissVelocity(_ velocityY: Float) -> Float { min(max(velocityY, -3000), 3000) }

func resolveImagePreviewVerticalDismissDecision(dragOffsetPx: Float, velocityPx: Float, containerHeightPx: Float) -> String {
    guard containerHeightPx > 0 else { return "SNAP_BACK" }
    if dragOffsetPx >= containerHeightPx * IMAGE_PREVIEW_VERTICAL_DISMISS_FRACTION { return "DISMISS" }
    if velocityPx >= IMAGE_PREVIEW_VERTICAL_DISMISS_FLICK_VELOCITY_PX && dragOffsetPx >= IMAGE_PREVIEW_VERTICAL_DISMISS_FLICK_MIN_OFFSET_PX { return "DISMISS" }
    if velocityPx <= -IMAGE_PREVIEW_VERTICAL_SNAP_BACK_OPPOSITE_VELOCITY_PX { return "SNAP_BACK" }
    return dragOffsetPx > 0 ? (velocityPx > 0 ? "DISMISS" : "SNAP_BACK") : "SNAP_BACK"
}

func quantizeImagePreviewBlur(_ radiusPx: Float) -> Float {
    (radiusPx / IMAGE_PREVIEW_BLUR_QUANTUM_PX).rounded() * IMAGE_PREVIEW_BLUR_QUANTUM_PX
}