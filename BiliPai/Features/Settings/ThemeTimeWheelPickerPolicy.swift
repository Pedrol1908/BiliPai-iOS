import Foundation

/// 上游 settings/screen/ThemeTimeWheelPicker.kt 的 Swift 对照：主题定时时间滚轮（小时 0..23、分钟 0..59 按 5 分钟步进、选中项吸附、确认回传与取消）。
struct ThemeTimeWheelPickerSpec: Equatable {
    var hour: Int
    var minute: Int
    var hourRange: [Int] = Array(0...23)
    var minuteRange: [Int]
    var snapPosition: String = "CENTER"
    var usesStepFiveMinutes: Bool = true
}

func resolveThemeTimeWheelPickerSpec(hour: Int, minute: Int, stepMinutes: Int = 5) -> ThemeTimeWheelPickerSpec {
    let step = max(stepMinutes, 1)
    let minutes = stride(from: 0, to: 60, by: step).map { $0 }
    let coercedMinute = minutes.min { abs($0 - minute) < abs($1 - minute) } ?? 0
    return ThemeTimeWheelPickerSpec(hour: min(max(hour, 0), 23), minute: coercedMinute, minuteRange: minutes)
}

func resolveThemeTimeWheelTotalMinutes(_ spec: ThemeTimeWheelPickerSpec) -> Int { spec.hour * 60 + spec.minute }
func resolveThemeTimeWheelFromMinutes(_ minutes: Int, stepMinutes: Int = 5) -> (hour: Int, minute: Int) {
    let m = ((minutes % 1440) + 1440) % 1440
    let step = max(stepMinutes, 1)
    let minute = min((m % 60 + step / 2) / step * step, 60 - step)
    return (m / 60, minute)
}