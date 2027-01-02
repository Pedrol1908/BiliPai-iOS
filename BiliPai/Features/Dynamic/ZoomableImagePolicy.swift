import Foundation

/// 上游 dynamic/components/ZoomableImage.kt 的 Swift 对照：可缩放图片（zoomable_image 标签、18% 越界橡皮筋渐近、双击按住纵向拖动 exp 缩放 ±2.5、边缘推过阈值 ±1 翻页与旋转适配缩放）。
let ZOOMABLE_IMAGE_TAG = "zoomable_image"
let ZOOMABLE_IMAGE_MAX_OVER_STRETCH_RATIO: Float = 0.18

func resolveZoomableRubberBandScaleSpec(oldScale: Float, rawScale: Float, maxScale: Float, allowRubberBand: Bool) -> Float {
    let safeMax = max(maxScale, 1)
    if !allowRubberBand { return min(max(rawScale, 1), safeMax) }
    if rawScale < 1 {
        let maxUnderStretch: Float = 0.18
        let currentStretch = max(1 - oldScale, 0)
        let rawDelta = oldScale < 1 ? oldScale - rawScale : 1 - rawScale
        let step = zoomableElasticPullStep(currentStretch: currentStretch, rawDelta: rawDelta, maxStretch: maxUnderStretch)
        return 1 - step.offset
    }
    if rawScale > safeMax {
        let maxOverStretch = safeMax * ZOOMABLE_IMAGE_MAX_OVER_STRETCH_RATIO
        let currentStretch = max(oldScale - safeMax, 0)
        let rawDelta = oldScale > safeMax ? rawScale - oldScale : rawScale - safeMax
        let step = zoomableElasticPullStep(currentStretch: currentStretch, rawDelta: rawDelta, maxStretch: maxOverStretch)
        return safeMax + step.offset
    }
    return rawScale
}

/// 渐近弹性步进：stretch 越大消耗越少，offset 趋近 maxStretch。
func zoomableElasticPullStep(currentStretch: Float, rawDelta: Float, maxStretch: Float) -> (offset: Float, consumed: Float) {
    let safeMax = max(maxStretch, 0.0001)
    let headroom = max(safeMax - currentStretch, 0)
    if rawDelta <= 0 || headroom <= 0 { return (min(max(currentStretch, -safeMax), safeMax), 0) }
    let ratio = min(rawDelta / (rawDelta + safeMax), 1)
    let consumed = min(headroom, headroom * ratio + rawDelta * (1 - ratio) * 0.35)
    let offset = min(currentStretch + consumed, safeMax)
    return (offset, consumed)
}

func resolveZoomableDoubleTapDragScaleSpec(baseScale: Float, totalDragYPx: Float, density: Float, maxScale: Float) -> Float {
    let safeBase = max(baseScale, 1)
    let safeDensity = max(density, 0.5)
    let drag = totalDragYPx.isFinite ? totalDragYPx : 0
    let exponent = min(max(drag / (180 * safeDensity), -2.5), 2.5)
    let rawScale = safeBase * exp(exponent)
    return resolveZoomableRubberBandScaleSpec(oldScale: safeBase, rawScale: rawScale, maxScale: maxScale, allowRubberBand: true)
}

func resolveZoomableEdgePagerHandoffDirectionSpec(offsetX: Float, panLimitX: Float, deltaX: Float, deltaY: Float, handoffOverPanPx: Float, hasPreviousPage: Bool, hasNextPage: Bool) -> Int {
    if !offsetX.isFinite || !panLimitX.isFinite || !deltaX.isFinite || !deltaY.isFinite || !handoffOverPanPx.isFinite || handoffOverPanPx <= 0 { return 0 }
    if abs(deltaX) <= abs(deltaY) * 1.25 { return 0 }
    let safeLimit = max(panLimitX, 0)
    if hasNextPage && deltaX < 0 && offsetX <= -(safeLimit + handoffOverPanPx) { return 1 }
    if hasPreviousPage && deltaX > 0 && offsetX >= safeLimit + handoffOverPanPx { return -1 }
    return 0
}

func resolveZoomableImageRotationFitScaleSpec(imageWidth: Int, imageHeight: Int, containerWidth: Int, containerHeight: Int, rotationDegrees: Float) -> Float {
    let rad = Double(rotationDegrees) * Double.pi / 180
    let quarterFactor = Float(abs(sin(rad)))
    if quarterFactor < 1e-4 || imageWidth <= 0 || imageHeight <= 0 || containerWidth <= 0 || containerHeight <= 0 { return 1 }
    let baseFit = min(Float(containerWidth) / Float(imageWidth), Float(containerHeight) / Float(imageHeight))
    return baseFit / max(quarterFactor, 1e-4)
}