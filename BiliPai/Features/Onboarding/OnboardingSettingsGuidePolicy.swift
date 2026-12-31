import Foundation

/// 上游 OnboardingSettingsGuidePolicy.kt 的 Swift 对照：首次引导三套设置预设与摘要。
enum OnboardingSettingsProfile: String, CaseIterable, Equatable {
    case recommended, performance, dataSaver
    var title: String {
        switch self { case .recommended: return "推荐默认"; case .performance: return "流畅优先"; case .dataSaver: return "省流量" }
    }
    var subtitle: String {
        switch self {
        case .recommended: return "MD3 跟随系统、原生底栏、五个纯文字顶部标签，默认轻量动效"
        case .performance: return "原生材质与底栏，关闭一镜到底与入场动效，减少视觉开销"
        case .dataSaver: return "移动网络自动省流量，封面更克制"
        }
    }
}

enum HomeTopLayoutOrder: Equatable {
    case searchThenTabs, tabsThenSearch
}

enum OnboardingDataSaverMode: Equatable {
    case off, mobileOnly
}

struct OnboardingSettingsGuidePreset: Equatable {
    let profile: OnboardingSettingsProfile
    let bottomBarFloating: Bool
    let bottomBarLiquidGlassEnabled: Bool
    let androidNativeLiquidGlassEnabled: Bool
    let bottomBarSearchEnabled: Bool
    let topTabLabelMode: Int
    let topTabOrderIds: [String]
    let topTabVisibleIds: Set<String>
    let homeTopLayoutOrder: HomeTopLayoutOrder
    let dataSaverMode: OnboardingDataSaverMode
    let lowQualityHomeCoverInDataSaver: Bool
    let cardTransitionEnabled: Bool
    let uiEntranceAnimationEnabled: Bool
    let summaryLines: [String]
}

let DEFAULT_ONBOARDING_TOP_TAB_IDS = ["RECOMMEND", "FOLLOW", "POPULAR", "LIVE", "GAME"]
let DEFAULT_CARD_TRANSITION_ENABLED = true

enum OnboardingSettingsGuidePolicy {
    static func resolveOnboardingSettingsGuidePreset(profile: OnboardingSettingsProfile) -> OnboardingSettingsGuidePreset {
        let baseSummary = [
            "默认使用 MD3 / Material 3",
            "使用原生材质和底栏，液态玻璃按需开启",
            "首页顶部标签纯文字显示 5 个"
        ]
        let standardMotionLine = "开启一镜到底，关闭直播实时画面过渡和加载占位动效"
        let commonOrder = DEFAULT_ONBOARDING_TOP_TAB_IDS
        let commonVisible = Set(DEFAULT_ONBOARDING_TOP_TAB_IDS)
        switch profile {
        case .recommended:
            return OnboardingSettingsGuidePreset(profile: profile, bottomBarFloating: false, bottomBarLiquidGlassEnabled: false, androidNativeLiquidGlassEnabled: false, bottomBarSearchEnabled: false, topTabLabelMode: 0, topTabOrderIds: commonOrder, topTabVisibleIds: commonVisible, homeTopLayoutOrder: .searchThenTabs, dataSaverMode: .off, lowQualityHomeCoverInDataSaver: false, cardTransitionEnabled: DEFAULT_CARD_TRANSITION_ENABLED, uiEntranceAnimationEnabled: true, summaryLines: baseSummary + [standardMotionLine])
        case .performance:
            return OnboardingSettingsGuidePreset(profile: profile, bottomBarFloating: false, bottomBarLiquidGlassEnabled: false, androidNativeLiquidGlassEnabled: false, bottomBarSearchEnabled: false, topTabLabelMode: 0, topTabOrderIds: commonOrder, topTabVisibleIds: commonVisible, homeTopLayoutOrder: .searchThenTabs, dataSaverMode: .off, lowQualityHomeCoverInDataSaver: false, cardTransitionEnabled: false, uiEntranceAnimationEnabled: false, summaryLines: baseSummary + ["关闭一镜到底、页面入场淡入与模糊特效，优先保证流畅"])
        case .dataSaver:
            return OnboardingSettingsGuidePreset(profile: profile, bottomBarFloating: false, bottomBarLiquidGlassEnabled: false, androidNativeLiquidGlassEnabled: false, bottomBarSearchEnabled: false, topTabLabelMode: 0, topTabOrderIds: commonOrder, topTabVisibleIds: commonVisible, homeTopLayoutOrder: .searchThenTabs, dataSaverMode: .mobileOnly, lowQualityHomeCoverInDataSaver: true, cardTransitionEnabled: DEFAULT_CARD_TRANSITION_ENABLED, uiEntranceAnimationEnabled: true, summaryLines: baseSummary + [standardMotionLine, "省流量时封面使用低清晰度"])
        }
    }
}