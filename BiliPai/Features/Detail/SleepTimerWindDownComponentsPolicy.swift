import Foundation

/// 上游 video/ui/components/SleepTimerWindDownComponents.kt 的 Swift 对照：睡眠定时渐弱组件（剩余倒计时、渐弱阶段、提前提示、自定义分钟校验与取消）。
struct SleepTimerWindDownComponentsSpec: Equatable {
    var isActive: Bool
    var remainingSeconds: Int
    var windDownPhase: Bool
    var showsPreEndNotice: Bool
    var canCancel: Bool
    var customMinutesError: String?
}

func resolveSleepTimerWindDownComponentsSpec(remainingSeconds: Int, totalSeconds: Int, windDownSeconds: Int = 60, customMinutesText: String?) -> SleepTimerWindDownComponentsSpec {
    let remaining = max(remainingSeconds, 0)
    let active = remaining > 0
    let windDown = active && remaining <= max(windDownSeconds, 0)
    let notice = active && totalSeconds > 0 && remaining <= min(60, totalSeconds / 4)
    var error: String? = nil
    if let text = customMinutesText, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        if Int(text) == nil { error = "请输入有效的分钟数" }
    }
    return SleepTimerWindDownComponentsSpec(isActive: active, remainingSeconds: remaining, windDownPhase: windDown, showsPreEndNotice: notice, canCancel: active, customMinutesError: error)
}

func resolveSleepTimerFormattedRemaining(_ seconds: Int) -> String {
    let s = max(seconds, 0)
    return String(format: "%02d:%02d", s / 60, s % 60)
}