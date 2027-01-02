import Foundation

/// 上游 plugin/EyeProtectionPlugin.kt 的 Swift 对照：护眼提醒内建插件（提醒开关、间隔分钟、冷却状态、效果提示与倒计时）。
let EYE_PROTECTION_PLUGIN_ID = "EYE_PROTECTION"
let PLUGIN_EFFECT_HINT_EYE_COOLDOWN_MS: Int64 = 3000

struct EyeProtectionPluginSpec: Equatable {
    var id: String = EYE_PROTECTION_PLUGIN_ID
    var enabled: Bool
    var reminderIntervalMinutes: Int
    var cooldownMs: Int64 = PLUGIN_EFFECT_HINT_EYE_COOLDOWN_MS
    var isInCooldown: Bool
    var showsEffectHint: Bool
}

func resolveEyeProtectionPluginSpec(enabled: Bool, intervalMinutes: Int, lastHintAtMs: Int64, nowMs: Int64) -> EyeProtectionPluginSpec {
    let interval = min(max(intervalMinutes, 5), 120)
    let inCooldown = lastHintAtMs > 0 && nowMs - lastHintAtMs < PLUGIN_EFFECT_HINT_EYE_COOLDOWN_MS
    return EyeProtectionPluginSpec(enabled: enabled, reminderIntervalMinutes: interval, isInCooldown: inCooldown, showsEffectHint: enabled && !inCooldown)
}

func resolveEyeProtectionNextReminderDelayMs(intervalMinutes: Int, elapsedSinceLastMs: Int64) -> Int64 {
    let total = Int64(min(max(intervalMinutes, 5), 120)) * 60_000
    return max(total - max(elapsedSinceLastMs, 0), 0)
}