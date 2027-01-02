import Foundation

/// 上游 settings/PlaybackCdnPreferenceMenu.kt 的 Swift 对照：CDN 测速弹窗（刻度 0/5/10/50/100/250/500/750/1000 Mbps 分段等角插值与 %.1f Mbps 文案）。
let CDN_SPEED_METER_TICKS: [Double] = [0, 5, 10, 50, 100, 250, 500, 750, 1_000]

func resolveCdnSpeedMeterFractionSpec(mbps: Double) -> Float {
    let upper = CDN_SPEED_METER_TICKS.firstIndex(where: { mbps < $0 }) ?? CDN_SPEED_METER_TICKS.count
    if upper <= 0 { return upper == 0 ? 0 : 1 }
    if upper >= CDN_SPEED_METER_TICKS.count { return 1 }
    let lower = CDN_SPEED_METER_TICKS[upper - 1]
    let within = (mbps - lower) / (CDN_SPEED_METER_TICKS[upper] - lower)
    return Float((Double(upper - 1) + within) / Double(CDN_SPEED_METER_TICKS.count - 1))
}

func formatCdnSpeedValueSpec(bytesPerSecond: Int64) -> String {
    String(format: "%.1f", Double(max(bytesPerSecond, 0)) * 8.0 / 1_000_000.0)
}

func formatCdnSpeedLabelSpec(bytesPerSecond: Int64) -> String {
    "\(formatCdnSpeedValueSpec(bytesPerSecond: bytesPerSecond)) Mbps"
}