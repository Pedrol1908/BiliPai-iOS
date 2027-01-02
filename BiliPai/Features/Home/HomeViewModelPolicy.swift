import Foundation

/// 上游 home/HomeViewModel.kt 的 Swift 对照：首页 ViewModel 策略（刷新撤销超时 5000ms 与启动视频预热超时 5000ms；启动视频候选要求 episodeId<=0 且 bvid 以 BV 开头（忽略大小写）；本地列表上限 500 与官方 pegasus.max_card_count 默认一致；今日观看模式 RELAX/LEARN 在插件模式、UI 模式与推荐模式之间双向映射；今日观看运行时配置字段：启用、模式、推荐策略、候选池模式、UP 排行上限、队列构建上限、队列预览上限、历史样本上限、护眼信号、显示 UP 排行、显示原因提示、启用瀑布流动画、瀑布指数、折叠态；后台裁剪非活跃分类状态；文案资源缺失时回退 fallback）。
let HOME_VIEW_MODEL_SPEC_REFRESH_UNDO_TIMEOUT_MS: Int64 = 5_000
let HOME_VIEW_MODEL_SPEC_STARTUP_VIDEO_PREWARM_TIMEOUT_MS: Int64 = 5_000
let HOME_VIEW_MODEL_SPEC_FEED_MAX_CARDS = 500

enum HomeViewModelSpecTodayWatchMode: String {
    case relax = "RELAX"
    case learn = "LEARN"
}

struct HomeViewModelSpecTodayWatchRuntimeConfig: Equatable {
    var enabled: Bool = false
    var mode: HomeViewModelSpecTodayWatchMode = .relax
    var recommendationStrategy: String = "DEFAULT"
    var candidatePoolMode: String = "DEFAULT"
    var upRankLimit: Int = 0
    var queueBuildLimit: Int = 0
    var queuePreviewLimit: Int = 0
    var historySampleLimit: Int = 0
    var linkEyeCareSignal: Bool = false
    var showUpRank: Bool = false
    var showReasonHint: Bool = false
    var enableWaterfallAnimation: Bool = false
    var waterfallExponent: Float = 1.0
    var collapsed: Bool = false
}

func isHomeViewModelSpecStartupVideoCandidate(episodeId: Int64, bvid: String) -> Bool {
    episodeId <= 0 && bvid.lowercased().hasPrefix("bv")
}

func resolveHomeViewModelSpecTodayWatchModeFromPlugin(_ raw: String) -> HomeViewModelSpecTodayWatchMode? {
    switch raw.uppercased() {
    case "RELAX": return .relax
    case "LEARN": return .learn
    default: return nil
    }
}

func resolveHomeViewModelSpecTodayWatchModeToPlugin(_ mode: HomeViewModelSpecTodayWatchMode) -> String {
    mode == .relax ? "RELAX" : "LEARN"
}

func resolveHomeViewModelSpecTodayWatchModeToRecommendation(_ mode: HomeViewModelSpecTodayWatchMode) -> String {
    mode == .relax ? "RELAX" : "LEARN"
}

func shouldContinueHomeViewModelSpecFeedLoading(currentCount: Int) -> Bool {
    currentCount < HOME_VIEW_MODEL_SPEC_FEED_MAX_CARDS
}

func shouldTrimHomeViewModelSpecCategoryState(isPageActive: Bool, isEffectivelyEmpty: Bool) -> Bool {
    !isPageActive && isEffectivelyEmpty
}

func resolveHomeViewModelSpecLocalizedText(resolved: String?, fallback: String) -> String {
    guard let resolved = resolved, !resolved.isEmpty else { return fallback }
    return resolved
}

func resolveHomeViewModelSpecRefreshUndoDeadline(nowMs: Int64) -> Int64 {
    nowMs + HOME_VIEW_MODEL_SPEC_REFRESH_UNDO_TIMEOUT_MS
}

func resolveHomeViewModelSpecStartupPrewarmDeadline(nowMs: Int64) -> Int64 {
    nowMs + HOME_VIEW_MODEL_SPEC_STARTUP_VIDEO_PREWARM_TIMEOUT_MS
}