import Foundation

/// 上游 TodayWatchMotionPolicy.kt 的 Swift 对照：今日必看瀑布流非线性入场延迟。
enum TodayWatchMotionPolicy {
    static func nonLinearWaterfallDelayMillis(index: Int, baseDelayMs: Int = 52, exponent: Float = 1.38, maxDelayMs: Int = 620) -> Int {
        guard index > 0 else { return 0 }
        let normalizedBase = max(baseDelayMs, 1)
        let normalizedExponent = min(max(Double(exponent), 1.0), 2.4)
        let delay = Int(Double(normalizedBase) * pow(Double(index), normalizedExponent))
        return min(delay, max(maxDelayMs, normalizedBase))
    }
}
