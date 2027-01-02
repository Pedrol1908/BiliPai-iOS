import Foundation

/// 上游 plugin/TodayWatchControls.kt 的 Swift 对照：今日推荐插件宿主侧配置控制（模式/折叠/推荐策略），即使推荐执行关闭仍可用。
enum TodayWatchControlsPluginMode: String, CaseIterable, Equatable {
    case relax = "RELAX", learn = "LEARN"
}

struct TodayWatchPluginConfig: Equatable {
    var currentMode: TodayWatchControlsPluginMode = .relax
    var collapsed: Bool = false
    var strategy: String = "BALANCED"
}

struct TodayWatchControls {
    private(set) var config: TodayWatchPluginConfig = TodayWatchPluginConfig()

    mutating func setCurrentMode(_ mode: TodayWatchControlsPluginMode) { config.currentMode = mode }
    mutating func setCollapsed(_ collapsed: Bool) { config.collapsed = collapsed }
    mutating func setRecommendationStrategy(_ strategy: String) { config.strategy = strategy }
}