import Foundation

/// 上游 settings/screen/DarkThemeSchedulePreference.kt 的 Swift 对照：深色模式定时开关（起止时间、跨午夜区间判定、时间选择弹窗确认与 HH:mm 格式化）。
struct DarkThemeScheduleState: Equatable {
    var enabled: Bool
    var startMinutes: Int
    var endMinutes: Int
    var showsTimePicker: Bool
}

func resolveThemeScheduleMinutes(hour: Int, minute: Int) -> Int {
    min(max(hour, 0), 23) * 60 + min(max(minute, 0), 59)
}

func isDarkThemeScheduleActive(schedule: DarkThemeScheduleState, minuteOfDay: Int) -> Bool {
    if !schedule.enabled { return false }
    let m = ((minuteOfDay % 1440) + 1440) % 1440
    let start = schedule.startMinutes
    let end = schedule.endMinutes
    if start == end { return false }
    if start < end { return m >= start && m < end }
    return m >= start || m < end
}

func formatThemeScheduleMinutes(_ minutes: Int) -> String {
    let m = ((minutes % 1440) + 1440) % 1440
    return String(format: "%02d:%02d", m / 60, m % 60)
}

func resolveDarkThemeScheduleAfterPickerConfirm(_ state: DarkThemeScheduleState, startMinutes: Int, endMinutes: Int) -> DarkThemeScheduleState {
    DarkThemeScheduleState(enabled: state.enabled, startMinutes: ((startMinutes % 1440) + 1440) % 1440, endMinutes: ((endMinutes % 1440) + 1440) % 1440, showsTimePicker: false)
}