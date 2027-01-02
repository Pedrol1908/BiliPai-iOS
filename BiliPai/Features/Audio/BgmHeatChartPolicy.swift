import Foundation

/// 上游 audio/bgm/BgmHeatChart.kt 的 Swift 对照：BGM 热度折线图数据（按时间排序、热度 0..1 钳制、空数据不渲染、无障碍描述）。
struct BgmHeatPoint: Equatable {
    var timestampMillis: Int64
    var heat: Float
}

func resolveBgmHeatPoints(_ raw: [(Int64, Float)]) -> [BgmHeatPoint] {
    var seen = Set<Int64>()
    var result: [BgmHeatPoint] = []
    for (ts, heat) in raw.sorted(by: { $0.0 < $1.0 }) where seen.insert(ts).inserted {
        let v = heat.isFinite ? min(max(heat, 0), 1) : 0
        result.append(BgmHeatPoint(timestampMillis: ts, heat: v))
    }
    return result
}

func shouldRenderBgmHeatChart(_ points: [BgmHeatPoint]) -> Bool { !points.isEmpty }
func resolveBgmHeatChartContentDescription(_ points: [BgmHeatPoint]) -> String {
    if points.isEmpty { return "热度数据为空" }
    let peak = points.map { $0.heat }.max() ?? 0
    return String(format: "热度走势，%d 个采样点，峰值 %.0f%%", points.count, peak * 100)
}