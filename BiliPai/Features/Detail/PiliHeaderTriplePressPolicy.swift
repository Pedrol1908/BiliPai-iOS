import Foundation

/// 上游 video/ui/overlay/PiliHeaderTriplePressState.kt 的 Swift 对照：顶栏长按三连 200ms 延迟、1200ms 蓄力、400ms 回退与已三连/单击点赞判定。
let PILI_HEADER_TRIPLE_DELAY_MILLIS: Int64 = 200
let PILI_HEADER_TRIPLE_HOLD_MILLIS: Int64 = 1200
let PILI_HEADER_TRIPLE_REVERSE_MILLIS: Int64 = 400

private func piliTripleEaseInOut(_ value: Float) -> Float {
    let t = min(max(value, 0), 1)
    if t < 0.5 { return 4 * t * t * t }
    let f = -2 * t + 2
    return 1 - (f * f * f) / 2
}

func resolvePiliHeaderTripleProgress(elapsedNanos: Int64) -> Float {
    let denominator = Float(PILI_HEADER_TRIPLE_HOLD_MILLIS) * 1_000_000
    let fraction = min(max(Float(max(elapsedNanos, 0)) / denominator, 0), 1)
    return piliTripleEaseInOut(fraction)
}

func shouldStartPiliHeaderTripleCharge(hasTriple: Bool) -> Bool {
    !hasTriple
}

func shouldTriggerPiliHeaderLikeOnRelease(tapUp: Bool, delayed: Bool) -> Bool {
    tapUp && delayed
}

func shouldShowAlreadyTripledPiliHeader(hasTriple: Bool) -> Bool {
    hasTriple
}

func resolvePiliHeaderTripleReverseMillis(hasProgress: Bool) -> Int64 {
    hasProgress ? PILI_HEADER_TRIPLE_REVERSE_MILLIS : 0
}