import Foundation

/// 上游 plugin/EyeProtectionPolicy.kt 的 Swift 对照：护眼定时窗口（跨午夜）、渐变进度、休息提醒、视觉状态、遮罩透明度与状态文案。
let EYE_WARM_FILTER_COLOR: UInt32 = 0xFFFFC07A
let EYE_MINUTES_PER_DAY = 24 * 60
let EYE_PLAYBACK_WEAKEN_FACTOR: Float = 0.42

struct EyeCareTuning: Equatable {
    var brightnessLevel: Float
    var warmFilterStrength: Float
    var reminderIntervalMinutes: Int
}

struct EyeVisualState: Equatable {
    var isActive: Bool
    var brightnessLevel: Float
    var warmFilterStrength: Float
    var scheduleProgress: Float
}

struct EyeOverlayPaint: Equatable {
    var dimAlpha: Float
    var warmAlpha: Float
    var warmColor: UInt32 = EYE_WARM_FILTER_COLOR
}

struct EyeProtectionStatusCopy: Equatable {
    var title: String
    var subtitle: String
    var isActive: Bool
}

struct EyeReminderDialogLayoutPolicy: Equatable {
    var useCompactSecondaryActions: Bool
    var maxHeightFraction: Float
}

enum EyeCarePreset: String, Equatable {
    case gentle, balanced, strong
}

func resolveEyeReminderDialogLayoutPolicy(screenHeightDp: Int) -> EyeReminderDialogLayoutPolicy {
    screenHeightDp <= 700 ? EyeReminderDialogLayoutPolicy(useCompactSecondaryActions: true, maxHeightFraction: 0.86) : EyeReminderDialogLayoutPolicy(useCompactSecondaryActions: false, maxHeightFraction: 0.92)
}

func minuteOfDay(hour: Int, minute: Int = 0) -> Int {
    min(max(hour, 0), 23) * 60 + min(max(minute, 0), 59)
}

private func wrapMinuteOfDay(_ value: Int) -> Int {
    let day = EYE_MINUTES_PER_DAY
    return ((value % day) + day) % day
}

func isWithinProtectionWindow(currentHour: Int, startHour: Int, endHour: Int) -> Bool {
    isWithinProtectionWindowMinutes(currentMinuteOfDay: minuteOfDay(hour: currentHour), startMinute: minuteOfDay(hour: startHour), endMinute: minuteOfDay(hour: endHour))
}

func isWithinProtectionWindowMinutes(currentMinuteOfDay: Int, startMinute: Int, endMinute: Int) -> Bool {
    let current = wrapMinuteOfDay(currentMinuteOfDay)
    let start = wrapMinuteOfDay(startMinute)
    let end = wrapMinuteOfDay(endMinute)
    if start > end { return current >= start || current < end }
    if start < end { return current >= start && current < end }
    return true
}

private func minutesSinceStart(_ currentMinuteOfDay: Int, _ startMinute: Int) -> Int {
    let current = wrapMinuteOfDay(currentMinuteOfDay)
    let start = wrapMinuteOfDay(startMinute)
    return current >= start ? current - start : EYE_MINUTES_PER_DAY - start + current
}

private func windowLengthMinutes(_ startMinute: Int, _ endMinute: Int) -> Int {
    let start = wrapMinuteOfDay(startMinute)
    let end = wrapMinuteOfDay(endMinute)
    if start == end { return EYE_MINUTES_PER_DAY }
    return end > start ? end - start : EYE_MINUTES_PER_DAY - start + end
}

func resolveScheduleProgress(currentMinuteOfDay: Int, startHour: Int, endHour: Int, rampMinutes: Int) -> Float {
    let startMinute = minuteOfDay(hour: startHour)
    let endMinute = minuteOfDay(hour: endHour)
    if !isWithinProtectionWindowMinutes(currentMinuteOfDay: currentMinuteOfDay, startMinute: startMinute, endMinute: endMinute) { return 0 }
    let elapsed = minutesSinceStart(currentMinuteOfDay, startMinute)
    let length = windowLengthMinutes(startMinute, endMinute)
    let remaining = max(length - elapsed, 0)
    let ramp = max(rampMinutes, 0)
    if ramp == 0 { return 1 }
    let fadeIn = min(max(Float(elapsed) / Float(ramp), 0), 1)
    let fadeOut = min(max(Float(remaining) / Float(ramp), 0), 1)
    let raw = min(fadeIn, fadeOut)
    return raw <= 0 ? 0.08 : raw
}

func shouldTriggerCareReminder(usageMinutes: Int, intervalMinutes: Int, snoozeUntilMinute: Int?, lastReminderMinute: Int?) -> Bool {
    if intervalMinutes <= 0 || usageMinutes <= 0 { return false }
    if let snooze = snoozeUntilMinute { return usageMinutes >= snooze }
    return usageMinutes - (lastReminderMinute ?? 0) >= intervalMinutes
}

func resolveMinutesUntilReminder(usageMinutes: Int, intervalMinutes: Int, snoozeUntilMinute: Int?, reminderEnabled: Bool, lastReminderMinute: Int? = nil) -> Int? {
    if !reminderEnabled || intervalMinutes <= 0 { return nil }
    if let snooze = snoozeUntilMinute, snooze > usageMinutes { return snooze - usageMinutes }
    return max(intervalMinutes - (usageMinutes - (lastReminderMinute ?? 0)), 0)
}

func isVisualEffectActive(forceEnabled: Bool, nightModeEnabled: Bool, currentHour: Int, startHour: Int, endHour: Int) -> Bool {
    isVisualEffectActive(forceEnabled: forceEnabled, nightModeEnabled: nightModeEnabled, currentMinuteOfDay: minuteOfDay(hour: currentHour), startHour: startHour, endHour: endHour, rampMinutes: 0)
}

func isVisualEffectActive(forceEnabled: Bool, nightModeEnabled: Bool, currentMinuteOfDay: Int, startHour: Int, endHour: Int, rampMinutes: Int) -> Bool {
    if forceEnabled { return true }
    if !nightModeEnabled { return false }
    return resolveScheduleProgress(currentMinuteOfDay: currentMinuteOfDay, startHour: startHour, endHour: endHour, rampMinutes: rampMinutes) > 0.01
}

func resolveEyeVisualState(settingsPreviewEnabled: Bool, forceEnabled: Bool, nightModeEnabled: Bool, currentHour: Int, startHour: Int, endHour: Int, brightnessLevel: Float, warmFilterStrength: Float) -> EyeVisualState {
    resolveEyeVisualState(settingsPreviewEnabled: settingsPreviewEnabled, forceEnabled: forceEnabled, nightModeEnabled: nightModeEnabled, currentMinuteOfDay: minuteOfDay(hour: currentHour), startHour: startHour, endHour: endHour, brightnessLevel: brightnessLevel, warmFilterStrength: warmFilterStrength, rampMinutes: 0)
}

func resolveEyeVisualState(settingsPreviewEnabled: Bool, forceEnabled: Bool, nightModeEnabled: Bool, currentMinuteOfDay: Int, startHour: Int, endHour: Int, brightnessLevel: Float, warmFilterStrength: Float, rampMinutes: Int) -> EyeVisualState {
    let clampedBrightness = min(max(brightnessLevel, 0.3), 1.0)
    let clampedWarmFilter = min(max(warmFilterStrength, 0), 0.5)
    let progress: Float
    if settingsPreviewEnabled || forceEnabled { progress = 1 }
    else if !nightModeEnabled { progress = 0 }
    else { progress = resolveScheduleProgress(currentMinuteOfDay: currentMinuteOfDay, startHour: startHour, endHour: endHour, rampMinutes: rampMinutes) }
    if progress > 0.01 {
        return EyeVisualState(isActive: true, brightnessLevel: 1 + (clampedBrightness - 1) * progress, warmFilterStrength: clampedWarmFilter * progress, scheduleProgress: progress)
    }
    return EyeVisualState(isActive: false, brightnessLevel: 1, warmFilterStrength: 0, scheduleProgress: 0)
}

func resolveEyeOverlayPaint(brightnessLevel: Float, warmFilterStrength: Float, playbackWeaken: Bool) -> EyeOverlayPaint {
    let weaken: Float = playbackWeaken ? EYE_PLAYBACK_WEAKEN_FACTOR : 1
    let dim = min(max((1 - min(max(brightnessLevel, 0.3), 1)) * 0.82 * weaken, 0), 0.50)
    let warm = min(max(min(max(warmFilterStrength, 0), 0.5) * 0.78 * weaken, 0), 0.34)
    return EyeOverlayPaint(dimAlpha: dim, warmAlpha: warm)
}

private func formatEyeClockHour(_ hour: Int) -> String {
    String(format: "%02d:00", wrapMinuteOfDay(hour * 60) / 60)
}

func resolveEyeProtectionStatusCopy(pluginEnabled: Bool, isActive: Bool, forceEnabled: Bool, nightModeEnabled: Bool, startHour: Int, endHour: Int, brightnessPercent: Int, warmPercent: Int, usageMinutes: Int, reminderEnabled: Bool, nextReminderInMinutes: Int?) -> EyeProtectionStatusCopy {
    if !pluginEnabled {
        return EyeProtectionStatusCopy(title: "护眼未开启", subtitle: "打开插件后会按定时或手动规则自动生效", isActive: false)
    }
    let tone = "亮度 \(brightnessPercent)% · 暖色 \(warmPercent)%"
    if isActive {
        let source: String
        if forceEnabled { source = "手动开启" }
        else if nightModeEnabled { source = "定时至 \(formatEyeClockHour(endHour))" }
        else { source = "当前生效" }
        let usage = usageMinutes > 0 ? " · 已使用 \(usageMinutes) 分钟" : ""
        let rest: String
        if reminderEnabled, let next = nextReminderInMinutes { rest = " · \(next) 分钟后提醒休息" } else { rest = "" }
        return EyeProtectionStatusCopy(title: "护眼已开启", subtitle: "\(source) · \(tone)\(usage)\(rest)", isActive: true)
    }
    if nightModeEnabled {
        return EyeProtectionStatusCopy(title: "定时护眼待机", subtitle: "将于 \(formatEyeClockHour(startHour)) 自动开启 · \(tone)", isActive: false)
    }
    return EyeProtectionStatusCopy(title: "护眼待机", subtitle: "打开「立即开启护眼」或设定时段后生效", isActive: false)
}

func tuningForPreset(_ preset: EyeCarePreset) -> EyeCareTuning {
    switch preset {
    case .gentle: return EyeCareTuning(brightnessLevel: 0.88, warmFilterStrength: 0.12, reminderIntervalMinutes: 45)
    case .balanced: return EyeCareTuning(brightnessLevel: 0.78, warmFilterStrength: 0.22, reminderIntervalMinutes: 30)
    case .strong: return EyeCareTuning(brightnessLevel: 0.68, warmFilterStrength: 0.34, reminderIntervalMinutes: 20)
    }
}