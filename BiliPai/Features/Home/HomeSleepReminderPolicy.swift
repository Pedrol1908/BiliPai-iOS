import Foundation

/// 上游 HomeSleepReminderPolicy.kt 的 Swift 对照：首页深夜睡眠提醒窗口、夜次与时间格式化。
struct SleepReminderConfig: Equatable {
    var enabled: Bool = false
    var bedtimeMinutesOfDay: Int = -1
    var dismissedNightKey: String = ""
}

enum HomeSleepReminderPolicy {
    static let autoDismissDelayMs: Int64 = 5000
    static let windowEndHour = 5
    static let defaultStartMinutes = 22 * 60 + 30
    static let presetMinutes = [-1, 22 * 60 + 30, 23 * 60, 23 * 60 + 30, 0, 30, 60]

    static func remainingFraction(elapsedMs: Int64, timeoutMs: Int64) -> Float {
        if timeoutMs <= 0 { return 0 }
        let clamped = min(max(elapsedMs, 0), timeoutMs)
        return 1 - Float(clamped) / Float(timeoutMs)
    }

    static func resolveNightKey(now: Date = Date(), calendar: Calendar = .current) -> String {
        var date = now
        let hour = calendar.component(.hour, from: now)
        if hour < windowEndHour, let previous = calendar.date(byAdding: .day, value: -1, to: now) { date = previous }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    static func resolveStartMinutes(bedtimeMinutesOfDay: Int) -> Int {
        (0..<(24 * 60)).contains(bedtimeMinutesOfDay) ? bedtimeMinutesOfDay : defaultStartMinutes
    }

    static func isWithinWindow(config: SleepReminderConfig, now: Date = Date(), calendar: Calendar = .current) -> Bool {
        if !config.enabled { return false }
        let start = resolveStartMinutes(bedtimeMinutesOfDay: config.bedtimeMinutesOfDay)
        let end = windowEndHour * 60
        let nowMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        if start >= end { return nowMinutes >= start || nowMinutes < end }
        return nowMinutes >= start && nowMinutes < end
    }

    static func shouldShowBanner(config: SleepReminderConfig, now: Date = Date(), calendar: Calendar = .current) -> Bool {
        if !isWithinWindow(config: config, now: now, calendar: calendar) { return false }
        return config.dismissedNightKey != resolveNightKey(now: now, calendar: calendar)
    }

    static func formatTime(minutesOfDay: Int) -> String {
        let normalized = ((minutesOfDay % 1440) + 1440) % 1440
        return String(format: "%02d:%02d", normalized / 60, normalized % 60)
    }
}