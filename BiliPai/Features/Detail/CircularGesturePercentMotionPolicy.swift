import Foundation

/// 上游 CircularGesturePercentMotionPolicy.kt 的 Swift 对照：圆形手势百分比提示动效与输入速度跟踪。
struct CircularGesturePercentMotionSpec: Equatable {
    let durationMillis: Int
    let blurRadiusDp: Float
}

enum CircularGesturePercentMotionPolicy {
    static func resolveMotion(previousPercent: Int, currentPercent: Int, elapsedMillis: Int64) -> CircularGesturePercentMotionSpec {
        let prev = min(max(previousPercent, 0), 100)
        let cur = min(max(currentPercent, 0), 100)
        let delta = abs(cur - prev)
        if delta == 0 { return CircularGesturePercentMotionSpec(durationMillis: 0, blurRadiusDp: 0) }
        let speed = Float(delta) * 1000 / Float(max(elapsedMillis, 1))
        let fastFraction = min(max((speed - 20) / 180, 0), 1)
        return CircularGesturePercentMotionSpec(durationMillis: Int((150 - 70 * fastFraction).rounded()), blurRadiusDp: 0.5 + fastFraction)
    }
}

final class CircularGesturePercentMotionTracker {
    private var previousPercent: Int?
    private var previousTimeMillis: Int64 = 0

    func update(percent: Int, nowMillis: Int64) -> CircularGesturePercentMotionSpec? {
        let elapsed = nowMillis - previousTimeMillis
        let previous = previousPercent
        previousPercent = percent
        previousTimeMillis = nowMillis
        guard let previous else { return nil }
        return CircularGesturePercentMotionPolicy.resolveMotion(previousPercent: previous, currentPercent: percent, elapsedMillis: elapsed)
    }
}