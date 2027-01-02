import Foundation

/// 上游 home/components/HomeTopReadabilityProtection.kt 的 Swift 对照：非玻璃首页顶栏渐进可读性遮罩（0.52 基础 / 0.84 顶边 / 0.64 标签峰值，底部 S 曲线归零）。
let HOME_TOP_PROGRESSIVE_SCRIM_BASE_ALPHA: Float = 0.52
let HOME_TOP_PROGRESSIVE_SCRIM_TOP_EDGE_ALPHA: Float = 0.84
let HOME_TOP_PROGRESSIVE_SCRIM_TAB_PEAK_ALPHA: Float = 0.64

func resolveHomeTopReadabilityStops(contentBottom: Float, tabTop: Float, tabBottom: Float, fadeBottom: Float, transition: Float, baseAlpha: Float, tabVisibility: Float) -> [(Float, Float)] {
    let end = max(fadeBottom, 1)
    let contentEnd = min(max(contentBottom, 0), end)
    let top = min(max(tabTop, 0), contentEnd)
    let bottom = min(max(tabBottom, top), contentEnd)
    let _ = max(transition, 1)
    let base = min(max(baseAlpha, 0), 1)
    let revealScale = min(max(base / HOME_TOP_PROGRESSIVE_SCRIM_BASE_ALPHA, 0), 1)
    let topEdgeAlpha = max(base, HOME_TOP_PROGRESSIVE_SCRIM_TOP_EDGE_ALPHA * revealScale)
    let tabPeak = min(max(HOME_TOP_PROGRESSIVE_SCRIM_TAB_PEAK_ALPHA * revealScale, base) * min(max(tabVisibility, 0), 1), 1)
    return [(0, topEdgeAlpha), (top, base), (bottom, tabPeak), (contentEnd, base * 0.5), (end, 0)]
}

func resolveHomeTopReadabilityAtOffset(_ stops: [(Float, Float)], offset: Float) -> Float {
    guard let first = stops.first else { return 0 }
    if offset <= first.0 { return first.1 }
    var previous = first
    for stop in stops.dropFirst() {
        if offset <= stop.0 {
            let span = max(stop.0 - previous.0, 0.0001)
            let t = (offset - previous.0) / span
            return previous.1 + (stop.1 - previous.1) * t
        }
        previous = stop
    }
    return previous.1
}