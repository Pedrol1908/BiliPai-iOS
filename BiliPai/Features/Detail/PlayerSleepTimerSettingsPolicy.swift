import Foundation

/// 上游 video/ui/components/PlayerSleepTimerSettings.kt 的 Swift 对照：播放器睡眠定时设置（预设分钟档位、自定义数字选择、播放完当前视频后停止开关、深夜建议与关闭定时）。
let PLAYER_SLEEP_TIMER_PRESET_MINUTES = [15, 30, 45, 60, 90, 120]

struct PlayerSleepTimerSettingsSpec: Equatable {
    var minutes: Int?
    var waitForCurrentVideoEnd: Bool
    var isCustomMinutes: Bool
    var showsLateNightSuggestion: Bool
    var canConfirm: Bool
    var isTimerActive: Bool
}

func resolvePlayerSleepTimerSettingsSpec(minutes: Int?, waitForCurrentVideoEnd: Bool, isLateNight: Bool) -> PlayerSleepTimerSettingsSpec {
    let valid = minutes.map { $0 > 0 } ?? false
    return PlayerSleepTimerSettingsSpec(minutes: minutes.flatMap { $0 > 0 ? $0 : nil }, waitForCurrentVideoEnd: waitForCurrentVideoEnd, isCustomMinutes: valid && !PLAYER_SLEEP_TIMER_PRESET_MINUTES.contains(minutes!), showsLateNightSuggestion: isLateNight, canConfirm: valid || waitForCurrentVideoEnd, isTimerActive: valid || waitForCurrentVideoEnd)
}

func resolvePlayerSleepTimerNextState(current: Int?, selecting preset: Int?, waitForEnd: Bool) -> Int? {
    if let preset = preset, preset > 0 { return preset }
    if waitForEnd { return nil }
    return current
}

func shouldSuggestPlayerSleepTimerLateNight(_ minuteOfDay: Int) -> Bool { minuteOfDay >= 22 * 60 || minuteOfDay < 3 * 60 }