import Foundation

/// 上游 PlayerSleepTimerPolicy.kt 的 Swift 对照：睡眠定时预设分钟列表。
enum PlayerSleepTimerPolicy {
    static func resolvePresets(minutes: Int?) -> [Int] {
        var values = [0, 15, 30, 45, 60]
        if let minutes { values.append(minutes) }
        return Array(Set(values)).sorted()
    }
}