import Foundation

/// 上游 LiquidGlassReadabilitySampling.kt 的 Swift 对照：按绘制通知合并采样液态玻璃可读性（初始 350ms、最小间隔 1500ms，静止时不靠定时器唤醒）。
private let READABILITY_INITIAL_DELAY_MILLIS: Int64 = 350
private let READABILITY_MIN_SAMPLE_INTERVAL_MILLIS: Int64 = 1_500

func sampleLiquidGlassReadabilityOnDraw(draws: AsyncStream<Void>, nowMillis: @escaping () -> Int64, sample: @escaping () async -> Void) async {
    var nextSampleAt = nowMillis() + READABILITY_INITIAL_DELAY_MILLIS
    var iterator = draws.makeAsyncIterator()
    while await iterator.next() != nil {
        let waitMs = max(nextSampleAt - nowMillis(), 0)
        if waitMs > 0 {
            try? await Task.sleep(nanoseconds: UInt64(waitMs) * 1_000_000)
        }
        await sample()
        nextSampleAt = nowMillis() + READABILITY_MIN_SAMPLE_INTERVAL_MILLIS
    }
}