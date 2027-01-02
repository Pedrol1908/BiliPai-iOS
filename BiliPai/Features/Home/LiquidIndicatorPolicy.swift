import Foundation

/// 上游 home/components/LiquidIndicator.kt 的 Swift 对照：液态指示器（顶部宽度比例 0.72/最小 52/内缩 18、液态 1.18×/88..120/1.18 比例上限、平移居中与边界钳制、镜头折射 58+54eased/84+96eased 与色散上限 0.06）。
struct LiquidLensProfileSpec: Equatable {
    var shouldRefract: Bool
    var motionFraction: Float
    var refractionAmount: Float
    var refractionHeight: Float
    var centerHighlightAlpha: Float
    var edgeCompressionAlpha: Float
    var aberrationStrength: Float
}

func resolveTopTabIndicatorWidthPx(itemWidthPx: Float, widthRatio: Float, minWidthPx: Float, horizontalInsetPx: Float) -> Float {
    if itemWidthPx <= 0 { return 0 }
    let minBound = min(minWidthPx, itemWidthPx)
    let maxWidth = max(itemWidthPx - horizontalInsetPx, minBound)
    let desired = itemWidthPx * widthRatio
    return min(max(desired, minBound), maxWidth)
}

func resolveLiquidIndicatorWidthPx(itemWidthPx: Float, widthMultiplier: Float, minWidthPx: Float, maxWidthPx: Float, maxWidthToItemRatio: Float = Float.infinity) -> Float {
    if itemWidthPx <= 0 { return 0 }
    let desiredWidth = itemWidthPx * widthMultiplier
    let designMax = max(maxWidthPx, 0)
    let ratioCap: Float = (maxWidthToItemRatio.isFinite && maxWidthToItemRatio > 0) ? itemWidthPx * maxWidthToItemRatio : Float.infinity
    let effectiveMax = min(designMax, ratioCap)
    let effectiveMin = min(max(minWidthPx, 0), effectiveMax)
    return min(max(desiredWidth, effectiveMin), effectiveMax)
}

func resolveIndicatorTranslationXPx(position: Float, itemWidthPx: Float, indicatorWidthPx: Float, startPaddingPx: Float, containerWidthPx: Float, clampToBounds: Bool, edgeInsetPx: Float, viewportShiftPx: Float = 0) -> Float {
    let centerOffset = (itemWidthPx - indicatorWidthPx) / 2
    let raw = startPaddingPx + position * itemWidthPx + centerOffset
    if !clampToBounds { return raw }
    let minX = max(edgeInsetPx, 0) + viewportShiftPx
    let maxX = max(containerWidthPx - indicatorWidthPx - edgeInsetPx + viewportShiftPx, minX)
    return min(max(raw, minX), maxX)
}

func resolveLiquidLensProfileSpec(isDragging: Bool, velocityPxPerSecond: Float, idleThresholdPxPerSecond: Float = 110, dragMotionFloor: Float = 0.22, lensIntensityBoost: Float = 1, edgeWarpBoost: Float = 1, chromaticBoost: Float = 1, velocityRangePxPerSecond: Float = 2600) -> LiquidLensProfileSpec {
    let speed = abs(velocityPxPerSecond)
    let safeRange = max(velocityRangePxPerSecond, 1)
    let safeFloor = min(max(dragMotionFloor, 0), 0.8)
    let safeLens = min(max(lensIntensityBoost, 0.8), 2.2)
    let safeEdge = min(max(edgeWarpBoost, 0.8), 2.2)
    let safeChroma = min(max(chromaticBoost, 0.8), 2.2)
    let baseMotion: Float = isDragging ? safeFloor : 0
    let speedMotion: Float = isDragging ? min(max(speed / safeRange, 0), 1) : min(max(max(speed - idleThresholdPxPerSecond, 0) / safeRange, 0), 1)
    let motion = min(max(baseMotion + speedMotion * (1 - baseMotion), 0), 1)
    let shouldRefract = isDragging || speed > idleThresholdPxPerSecond
    if !shouldRefract {
        return LiquidLensProfileSpec(shouldRefract: false, motionFraction: 0, refractionAmount: 0, refractionHeight: 0, centerHighlightAlpha: 0, edgeCompressionAlpha: 0, aberrationStrength: 0)
    }
    let eased = motion * motion * (3 - 2 * motion)
    return LiquidLensProfileSpec(shouldRefract: true, motionFraction: motion, refractionAmount: (58 + eased * 54) * safeLens, refractionHeight: (84 + eased * 96) * (0.9 + safeLens * 0.1), centerHighlightAlpha: 0.12 + eased * 0.16, edgeCompressionAlpha: (0.06 + eased * 0.16) * safeEdge, aberrationStrength: min(max((0.008 + eased * 0.024) * safeChroma, 0), 0.06))
}