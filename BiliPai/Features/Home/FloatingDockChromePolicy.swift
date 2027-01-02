import Foundation

/// 上游 home/components/FloatingDockChrome.kt 的 Swift 对照：悬浮坞玻璃装饰（指示器光学缩放 rest/参考高度钳制 0..1、色散边缘带 22%×按压进展并在 gapOnly/非横向时返回 nil/0）。
let LIGHT_REF_X: Float = 0.5
let LIGHT_REF_Y: Float = 0.7

func homeIndicatorOpticalScaleSpec(restHeightDp: Float, referenceIndicatorHeightDp: Float) -> Float {
    guard referenceIndicatorHeightDp > 0 else { return 0 }
    return min(max(restHeightDp / referenceIndicatorHeightDp, 0), 1)
}

func resolveHomeIndicatorChromaticEdgeBandDpSpec(restHeightDp: Float, progress: Float, gapBandDp: Float, chromaticAberration: Float, chromaticBandHorizontal: Bool, gapOnlyDispersion: Bool) -> Float? {
    if chromaticAberration <= 0 { return nil }
    if gapOnlyDispersion { return max(gapBandDp, 0) }
    if !chromaticBandHorizontal { return nil }
    let pressed = min(max(progress, 0), 1)
    if pressed <= 0.001 { return 0 }
    let minEdge = max(restHeightDp * 0.22 * pressed, 0)
    return min(max(max(gapBandDp, 0), minEdge), restHeightDp / 2)
}