import Foundation

/// 上游 ProfileDashboardPolicy.kt 的 Swift 对照：等级进度与默认快捷入口。
struct ProfileLevelProgress: Equatable {
    let progress: Float
    let currentExp: Int
    let nextExp: Int
}

enum ProfileDashboardShortcut: String, CaseIterable {
    case download, history, subscription, watchLater
}

enum ProfileDashboardPolicy {
    static func resolveLevelProgress(currentMinExp: Int, currentExp: Int, nextExp: Int) -> ProfileLevelProgress {
        let safeCurrent = max(currentExp, currentMinExp)
        let safeNext = max(nextExp, safeCurrent)
        let range = max(safeNext - currentMinExp, 1)
        let progress = Float(safeCurrent - currentMinExp) / Float(range)
        return ProfileLevelProgress(progress: min(max(progress, 0), 1), currentExp: safeCurrent, nextExp: safeNext)
    }

    static func defaultShortcuts() -> [ProfileDashboardShortcut] {
        [.download, .history, .subscription, .watchLater]
    }
}
