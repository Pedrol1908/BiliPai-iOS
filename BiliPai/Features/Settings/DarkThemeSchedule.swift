import Foundation

/// 上游 DarkThemeSchedule.kt 的 Swift 对照：深色主题定时区间。
struct DarkThemeSchedule: Equatable {
    var enabled: Bool = false
    var startMinute: Int = 22 * 60
    var endMinute: Int = 7 * 60
}

enum DarkThemeSchedulePolicy {
    static func isScheduledDarkTheme(schedule: DarkThemeSchedule, minuteOfDay: Int) -> Bool {
        let start = min(max(schedule.startMinute, 0), 1439)
        let end = min(max(schedule.endMinute, 0), 1439)
        let now = min(max(minuteOfDay, 0), 1439)
        if !schedule.enabled || start == end { return false }
        if start < end { return now >= start && now < end }
        return now >= start || now < end
    }

    static func formatTime(minute: Int) -> String {
        String(format: "%02d:%02d", minute / 60, minute % 60)
    }

    static func normalize(_ schedule: DarkThemeSchedule) -> DarkThemeSchedule {
        let start = min(max(schedule.startMinute, 0), 1439)
        let end = min(max(schedule.endMinute, 0), 1439)
        if start == end { return DarkThemeSchedule() }
        var copy = schedule
        copy.startMinute = start
        copy.endMinute = end
        return copy
    }
}
