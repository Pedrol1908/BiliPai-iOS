import Foundation

/// 上游 SleepTimerFadePolicy.kt 的 Swift 对照：睡眠定时渐弱窗口/音量曲线、深夜时段与结束文案。
let SLEEP_TIMER_FADE_DURATION_DEFAULT_SEC = 12
let SLEEP_TIMER_FADE_DURATION_MIN_SEC = 3
let SLEEP_TIMER_FADE_DURATION_MAX_SEC = 120
let SLEEP_TIMER_FADE_DURATION_MS: Int64 = Int64(SLEEP_TIMER_FADE_DURATION_DEFAULT_SEC) * 1000
let SLEEP_TIMER_FADE_DURATION_PRESETS_SEC = [5, 12, 20, 30]
let SLEEP_TIMER_FADE_STEP_MS: Int64 = 200
let SLEEP_TIMER_VOLUME_RESTORE_DELAY_MS: Int64 = 120
let SLEEP_TIMER_QUICK_EXTEND_MINUTES = 15

struct SleepTimerFinishedEvent: Equatable {
    let id: Int64
    let message: String
    let wasAfterCurrent: Bool
    let isLateNight: Bool
    var durationMinutes: Int? = nil
}

enum SleepTimerFadePolicy {
    static func normalizeSleepTimerFadeDurationSec(_ seconds: Int) -> Int {
        min(max(seconds, SLEEP_TIMER_FADE_DURATION_MIN_SEC), SLEEP_TIMER_FADE_DURATION_MAX_SEC)
    }

    static func parseSleepTimerFadeDurationInput(_ raw: String) -> Int? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }
        guard let parsed = Int(trimmed) else { return nil }
        return (SLEEP_TIMER_FADE_DURATION_MIN_SEC...SLEEP_TIMER_FADE_DURATION_MAX_SEC).contains(parsed) ? parsed : nil
    }

    static func resolveSleepTimerFadeWindowMs(remainingMs: Int64, fadeEnabled: Bool, configuredFadeMs: Int64 = SLEEP_TIMER_FADE_DURATION_MS) -> Int64 {
        if !fadeEnabled || remainingMs <= 0 || configuredFadeMs <= 0 { return 0 }
        return min(remainingMs, configuredFadeMs)
    }

    static func resolveSleepTimerPostWakeDelayMs(remainingMs: Int64, fadeWindowMs: Int64) -> Int64 {
        max(0, remainingMs - fadeWindowMs)
    }

    static func computeSleepTimerFadeVolumeFactor(elapsedFadeMs: Int64, totalFadeMs: Int64) -> Float {
        if totalFadeMs <= 0 { return 0 }
        let progress = min(max(Double(elapsedFadeMs) / Double(totalFadeMs), 0), 1)
        let cosine = 0.5 * (1 + cos(Double.pi * progress))
        return Float(min(max(cosine * cosine, 0), 1))
    }

    static func isLateNightSleepSuggestionHour(hourOfDay: Int, minuteOfHour: Int = 0) -> Bool {
        if !(0...23).contains(hourOfDay) || !(0...59).contains(minuteOfHour) { return false }
        return hourOfDay > 22 || (hourOfDay == 22 && minuteOfHour >= 30) || hourOfDay < 5
    }

    static func isCurrentlyLateNightForSleepSuggestion(now: Date = Date(), calendar: Calendar = .current) -> Bool {
        let components = calendar.dateComponents([.hour, .minute], from: now)
        return isLateNightSleepSuggestionHour(hourOfDay: components.hour ?? 0, minuteOfHour: components.minute ?? 0)
    }

    static func resolveSleepTimerWindDownMessage(wasAfterCurrent: Bool, isLateNight: Bool) -> String {
        if isLateNight && wasAfterCurrent { return "本集已播完，晚安好梦" }
        if isLateNight { return "晚安，今晚就先到这里啦" }
        if wasAfterCurrent { return "当前内容已播完，已暂停播放" }
        return "定时结束，已轻柔暂停播放"
    }

    static func resolveSleepTimerRepeatMinutes(_ event: SleepTimerFinishedEvent) -> Int {
        if let minutes = event.durationMinutes, minutes > 0 { return minutes }
        return SLEEP_TIMER_QUICK_EXTEND_MINUTES
    }
}