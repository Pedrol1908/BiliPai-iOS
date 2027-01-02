import Foundation

/// 上游 plugin/TodayWatchPlugin.kt 的 Swift 对照：今日推荐插件配置（RELAX/LEARN 模式、LOCAL/EXPANDED 候选池、BALANCED 策略与 5/20/6/80 上限、1.38 瀑布指数等 14 项默认值和模式映射）。
enum TodayWatchPluginModeSpec: String, Equatable, CaseIterable { case relax = "RELAX", learn = "LEARN" }
enum TodayWatchCandidatePoolModeSpec: String, Equatable, CaseIterable { case local = "LOCAL", expanded = "EXPANDED" }

struct TodayWatchPluginConfigSpec: Equatable {
    var currentMode: TodayWatchPluginModeSpec = .relax
    var recommendationStrategy: String = "BALANCED"
    var candidatePoolMode: TodayWatchCandidatePoolModeSpec = .local
    var upRankLimit: Int = 5
    var queueBuildLimit: Int = 20
    var queuePreviewLimit: Int = 6
    var historySampleLimit: Int = 80
    var linkEyeCareSignal: Bool = true
    var showUpRank: Bool = true
    var showReasonHint: Bool = true
    var enableWaterfallAnimation: Bool = true
    var waterfallExponent: Float = 1.38
    var collapsed: Bool = false
    var refreshTriggerToken: Int64 = 0
}

func resolveTodayWatchPluginConfigSpec(currentMode: TodayWatchPluginModeSpec, recommendationStrategy: String, candidatePoolMode: TodayWatchCandidatePoolModeSpec, upRankLimit: Int, queueBuildLimit: Int, queuePreviewLimit: Int, historySampleLimit: Int, linkEyeCareSignal: Bool, showUpRank: Bool, showReasonHint: Bool, enableWaterfallAnimation: Bool, waterfallExponent: Float, collapsed: Bool, refreshTriggerToken: Int64) -> TodayWatchPluginConfigSpec {
    TodayWatchPluginConfigSpec(currentMode: currentMode, recommendationStrategy: recommendationStrategy, candidatePoolMode: candidatePoolMode, upRankLimit: max(upRankLimit, 1), queueBuildLimit: max(queueBuildLimit, 1), queuePreviewLimit: max(queuePreviewLimit, 1), historySampleLimit: max(historySampleLimit, 1), linkEyeCareSignal: linkEyeCareSignal, showUpRank: showUpRank, showReasonHint: showReasonHint, enableWaterfallAnimation: enableWaterfallAnimation, waterfallExponent: max(waterfallExponent, 1), collapsed: collapsed, refreshTriggerToken: refreshTriggerToken)
}

func resolveTodayWatchModeFromRecommendationModeSpec(_ mode: String) -> TodayWatchPluginModeSpec {
    mode == "LEARN" ? .learn : .relax
}