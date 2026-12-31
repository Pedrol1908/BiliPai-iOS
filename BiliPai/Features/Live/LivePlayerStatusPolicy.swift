import Foundation

/// 上游 live/components/LivePlayerStatus.kt 的 Swift 对照：全屏控制栏电量百分比换算与文案。
func resolveLiveBatteryPercent(level: Int, scale: Int) -> Int? {
    guard level >= 0, scale > 0 else { return nil }
    return min(max(level * 100 / scale, 0), 100)
}

func formatLiveBatteryText(_ percent: Int?) -> String {
    guard let percent else { return "—%" }
    return "\(percent)%"
}