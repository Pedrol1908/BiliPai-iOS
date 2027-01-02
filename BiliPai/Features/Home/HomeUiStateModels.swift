import Foundation

/// 上游 home/HomeUiState.kt 的 Swift 对照：用户状态、直播子分类、今日推荐卡片配置与分类标签辅助（分类枚举复用已有 HomeCategory/PopularSubCategory）。
struct UserState: Equatable {
    var isLogin: Bool = false
    var face: String = ""
    var name: String = ""
    var mid: Int64 = 0
    var level: Int = 0
    var isSeniorMember: Bool = false
    var currentLevelMinExp: Int = 0
    var currentLevelExp: Int = 0
    var nextLevelExp: Int = 0
    var coin: Double = 0
    var bcoin: Double = 0
    var following: Int = 0
    var follower: Int = 0
    var dynamic: Int = 0
    var isVip: Bool = false
    var vipLabel: String = ""
    var vipType: Int = 0
    var officialVerifyType: Int = -1
    var topPhoto: String = ""
}

enum LiveSubCategory: String, CaseIterable, Equatable {
    case followed = "FOLLOWED"
    case popular = "POPULAR"

    var label: String { self == .followed ? "关注" : "热门" }
}

struct TodayWatchCardUiConfig: Equatable {
    var showUpRank: Bool = true
    var showReasonHint: Bool = true
    var queuePreviewLimit: Int = 6
    var enableWaterfallAnimation: Bool = true
    var waterfallExponent: Float = 1.38
    var strategy: String = "BALANCED"
}

func resolveHomeCategoryLabel(_ category: HomeCategory) -> String {
    switch category {
    case .recommend: return "推荐"
    case .follow: return "关注"
    case .popular: return "热门"
    case .live: return "直播"
    case .anime: return "追番"
    case .game: return "游戏"
    case .knowledge: return "知识"
    case .tech: return "科技"
    default: return category.rawValue
    }
}

func resolveHomeCategoryTid(_ category: HomeCategory) -> Int {
    switch category {
    case .anime: return 13
    case .game: return 4
    case .knowledge: return 36
    case .tech: return 188
    default: return 0
    }
}

func resolveLiveSubCategoryLabel(_ subCategory: LiveSubCategory) -> String { subCategory.label }

func resolvePopularSubCategoryLabel(_ subCategory: PopularSubCategory) -> String {
    switch subCategory {
    case .comprehensive: return "综合热门"
    case .weekly: return "每周必看"
    case .precious: return "入站必刷"
    case .all: return "全部"
    default: return "热门"
    }
}

func resolveTodayWatchModeLabel(_ mode: TodayWatchMode) -> String {
    mode == .relax ? "今晚轻松看" : "深度学习看"
}