import Foundation

/// 上游 plugin/EyeProtectionSettings.kt 的 Swift 对照：护眼设置页状态快照（插件启用/夜间生效/强制开关/夜间时段/亮度与暖色百分比、使用分钟与下次提醒分钟）。
struct EyeProtectionSettingsSnapshotSpec: Equatable {
    var pluginEnabled: Bool
    var nightModeActive: Bool
    var forceEnabled: Bool
    var nightModeEnabled: Bool
    var nightStartHour: Int
    var nightEndHour: Int
    var brightnessPercent: Int
    var warmPercent: Int
    var usageMinutes: Int
    var reminderEnabled: Bool
    var nextReminderInMinutes: Int?
    var statusSummary: String
}

func resolveEyeProtectionSettingsSnapshotSpec(pluginEnabled: Bool, nightModeActive: Bool, forceEnabled: Bool, nightModeEnabled: Bool, nightStartHour: Int, nightEndHour: Int, brightnessLevel: Float, warmFilterStrength: Float, usageMinutes: Int, reminderEnabled: Bool, nextReminderInMinutes: Int?) -> EyeProtectionSettingsSnapshotSpec {
    let brightness = Int((min(max(brightnessLevel, 0), 1) * 100).rounded())
    let warm = Int((min(max(warmFilterStrength, 0), 1) * 100).rounded())
    let summary: String
    if !pluginEnabled { summary = "护眼插件未启用" }
    else if forceEnabled || nightModeActive { summary = nightModeEnabled ? "夜间护眼生效中（\(nightStartHour)–\(nightEndHour) 时，减亮 \(brightness)% · 暖色 \(warm)%）" : "护眼生效中（减亮 \(brightness)% · 暖色 \(warm)%）" }
    else if reminderEnabled, let next = nextReminderInMinutes { summary = "已使用 \(max(usageMinutes, 0)) 分钟，\(max(next, 0)) 分钟后提醒休息" }
    else { summary = "已使用 \(max(usageMinutes, 0)) 分钟" }
    return EyeProtectionSettingsSnapshotSpec(pluginEnabled: pluginEnabled, nightModeActive: nightModeActive, forceEnabled: forceEnabled, nightModeEnabled: nightModeEnabled, nightStartHour: nightStartHour, nightEndHour: nightEndHour, brightnessPercent: brightness, warmPercent: warm, usageMinutes: max(usageMinutes, 0), reminderEnabled: reminderEnabled, nextReminderInMinutes: nextReminderInMinutes, statusSummary: summary)
}