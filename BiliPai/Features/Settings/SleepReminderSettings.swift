import SwiftUI

/// 深夜睡眠提醒（适配上游 HomeSleepReminderPolicy / HomeSleepReminderOverlay）
@MainActor
final class SleepReminderSettings: ObservableObject {
    static let shared = SleepReminderSettings()
    @Published var enabled: Bool { didSet { UserDefaults.standard.set(enabled, forKey: "bilipai.sleep.enabled") } }
    /// 提醒开始时间的分钟数（0...1439）；-1 表示默认 22:30
    @Published var bedtimeMinutesOfDay: Int { didSet { UserDefaults.standard.set(bedtimeMinutesOfDay, forKey: "bilipai.sleep.bedtime") } }
    private(set) var dismissedNightKey: String { didSet { UserDefaults.standard.set(dismissedNightKey, forKey: "bilipai.sleep.dismissedNight") } }

    static let presets: [(Int, String)] = [
        (-1, "默认 22:30"), (22 * 60 + 30, "22:30"), (23 * 60, "23:00"), (23 * 60 + 30, "23:30"),
        (0, "00:00"), (30, "00:30"), (60, "01:00")
    ]

    private init() {
        let u = UserDefaults.standard
        enabled = u.bool(forKey: "bilipai.sleep.enabled")
        bedtimeMinutesOfDay = u.object(forKey: "bilipai.sleep.bedtime") as? Int ?? -1
        dismissedNightKey = u.string(forKey: "bilipai.sleep.dismissedNight") ?? ""
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
    }

    func reload() {
        let u = UserDefaults.standard
        enabled = u.bool(forKey: "bilipai.sleep.enabled")
        bedtimeMinutesOfDay = u.object(forKey: "bilipai.sleep.bedtime") as? Int ?? -1
        dismissedNightKey = u.string(forKey: "bilipai.sleep.dismissedNight") ?? ""
    }

    var resolvedStartMinutes: Int {
        if bedtimeMinutesOfDay >= 0 && bedtimeMinutesOfDay < 24 * 60 { return bedtimeMinutesOfDay }
        return 22 * 60 + 30
    }

    var bedtimeText: String {
        let normalized = ((resolvedStartMinutes % (24 * 60)) + 24 * 60) % (24 * 60)
        return String(format: "%02d:%02d", normalized / 60, normalized % 60)
    }

    func nightKey(for now: Date = Date()) -> String {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: now)
        let logicalDate = hour < 5 ? (calendar.date(byAdding: .day, value: -1, to: now) ?? now) : now
        let comps = calendar.dateComponents([.year, .month, .day], from: logicalDate)
        return String(format: "%04d-%02d-%02d", comps.year ?? 0, comps.month ?? 0, comps.day ?? 0)
    }

    func isWithinWindow(now: Date = Date()) -> Bool {
        guard enabled else { return false }
        let start = resolvedStartMinutes
        let end = 5 * 60
        let calendar = Calendar.current
        let nowMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        if start >= end {
            return nowMinutes >= start || nowMinutes < end
        } else {
            return nowMinutes >= start && nowMinutes < end
        }
    }

    func shouldShow(now: Date = Date()) -> Bool {
        guard isWithinWindow(now: now) else { return false }
        return dismissedNightKey != nightKey(for: now)
    }

    func dismissTonight(now: Date = Date()) {
        dismissedNightKey = nightKey(for: now)
    }
}
