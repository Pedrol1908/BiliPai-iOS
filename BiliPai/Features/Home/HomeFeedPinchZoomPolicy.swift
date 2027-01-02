import Foundation

/// 上游 home/HomeFeedPinchZoomPolicy.kt 的 Swift 对照：首页信息流双指缩放（1.25/0.80 换档、0.05 激活、55%→100% 预热模糊 3.5dp、跨档双层 14/11dp 模糊交接、列数边界与橡皮筋阻尼）。
let PINCH_ZOOM_IN_FACTOR: Float = 1.25
let PINCH_ZOOM_OUT_FACTOR: Float = 0.80
let PINCH_ACTIVATION_THRESHOLD: Float = 0.05
let PINCH_ANTICIPATION_BLUR_MAX_DP: Float = 3.5
let PINCH_OUTGOING_BLUR_MAX_DP: Float = 14.0
let PINCH_INCOMING_BLUR_MAX_DP: Float = 11.0
let PINCH_OUTGOING_FADE_END: Float = 0.68
let PINCH_INCOMING_BLUR_CLEAR_END: Float = 0.96

struct PinchCrossfadeFrameSpec: Equatable {
    var outgoingAlpha: Float
    var outgoingScale: Float
    var outgoingBlurDp: Float
    var incomingScale: Float
    var incomingBlurDp: Float
}

func pinchSmoothstep(edge0: Float, edge1: Float, x: Float) -> Float {
    if edge1 <= edge0 { return x >= edge1 ? 1 : 0 }
    let u = min(max((x - edge0) / (edge1 - edge0), 0), 1)
    return u * u * (3 - 2 * u)
}

func resolvePinchAnticipationBlurDp(cumulativeZoom: Float, currentColumns: Int, boundsMin: Int, boundsMax: Int, blurAllowed: Bool) -> Float {
    if !blurAllowed || !cumulativeZoom.isFinite { return 0 }
    var approach: Float = 0
    if cumulativeZoom > 1 && currentColumns > boundsMin {
        approach = min(max((cumulativeZoom - 1) / (PINCH_ZOOM_IN_FACTOR - 1), 0), 1)
    } else if cumulativeZoom < 1 && currentColumns < boundsMax {
        approach = min(max((1 - cumulativeZoom) / (1 - PINCH_ZOOM_OUT_FACTOR), 0), 1)
    }
    return PINCH_ANTICIPATION_BLUR_MAX_DP * pinchSmoothstep(edge0: 0.55, edge1: 1.0, x: approach)
}

func resolvePinchCrossfadeFrame(progress: Float, expandedCards: Bool, outgoingStartScale: Float, blurAllowed: Bool) -> PinchCrossfadeFrameSpec {
    let t = progress.isFinite ? min(max(progress, 0), 1) : 1
    let start = outgoingStartScale.isFinite ? min(max(outgoingStartScale, 0.70), 1.35) : 1
    let fadeOut = pinchSmoothstep(edge0: 0, edge1: PINCH_OUTGOING_FADE_END, x: t)
    let outgoingAlpha = min(max(1 - fadeOut, 0), 1)
    let outgoingTarget = expandedCards ? min(start + 0.14, 1.42) : max(start - 0.10, 0.66)
    let outgoingScale = start + (outgoingTarget - start) * fadeOut
    let incomingStart: Float = expandedCards ? 0.86 : 1.14
    let incomingScale = incomingStart + (1 - incomingStart) * t
    let outgoingBlur = (blurAllowed && outgoingAlpha > 0.001) ? PINCH_ANTICIPATION_BLUR_MAX_DP + (PINCH_OUTGOING_BLUR_MAX_DP - PINCH_ANTICIPATION_BLUR_MAX_DP) * fadeOut : 0
    let incomingBlur: Float
    if blurAllowed && t < PINCH_INCOMING_BLUR_CLEAR_END {
        let focusOut = 1 - pinchSmoothstep(edge0: 0, edge1: PINCH_INCOMING_BLUR_CLEAR_END, x: t)
        incomingBlur = PINCH_INCOMING_BLUR_MAX_DP * focusOut * focusOut
    } else {
        incomingBlur = 0
    }
    return PinchCrossfadeFrameSpec(outgoingAlpha: outgoingAlpha, outgoingScale: outgoingScale, outgoingBlurDp: outgoingBlur, incomingScale: incomingScale, incomingBlurDp: incomingBlur)
}

func resolveHomeFeedPinchColumnBoundsSpec(displayMode: Int, contentWidthDp: Int) -> (min: Int, max: Int) {
    if displayMode == 1 { return (1, 1) }
    let minColumns = contentWidthDp >= 900 ? 2 : 1
    let maxColumns: Int
    if contentWidthDp >= 1200 { maxColumns = 7 }
    else if contentWidthDp >= 840 { maxColumns = 6 }
    else if contentWidthDp >= 600 { maxColumns = 5 }
    else if contentWidthDp >= 380 { maxColumns = 4 }
    else if contentWidthDp >= 300 { maxColumns = 2 }
    else { maxColumns = 1 }
    return (minColumns, maxColumns)
}

func calculatePinchStepColumnsSpec(currentColumns: Int, cumulativeZoom: Float, boundsMin: Int, boundsMax: Int) -> (columns: Int, cumulativeZoom: Float) {
    if cumulativeZoom >= PINCH_ZOOM_IN_FACTOR {
        return (min(max(currentColumns - 1, boundsMin), boundsMax), 1.0)
    }
    if cumulativeZoom <= PINCH_ZOOM_OUT_FACTOR {
        return (min(max(currentColumns + 1, boundsMin), boundsMax), 1.0)
    }
    return (currentColumns, min(max(cumulativeZoom, 0.5), 2.0))
}

func calculatePinchVisualScaleSpec(cumulativeZoom: Float, currentColumns: Int, boundsMin: Int, boundsMax: Int) -> Float {
    if cumulativeZoom >= 1 {
        if currentColumns <= boundsMin { return min(max(1 + (cumulativeZoom - 1) * 0.25, 1), 1.15) }
        return min(max(cumulativeZoom, 0.70), 1.35)
    }
    if currentColumns >= boundsMax { return min(max(1 - (1 - cumulativeZoom) * 0.25, 0.85), 1) }
    return min(max(cumulativeZoom, 0.70), 1.35)
}