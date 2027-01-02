import Foundation

/// 上游 onboarding/OnboardingScreen.kt 的 Swift 对照：引导页（六页主题：问题反馈/公告/开源/社区/隐私政策/公开信息；当前页导航、跳过与完成、底部导航栏内边距）。
let ONBOARDING_PAGE_TITLES: [String] = ["问题反馈", "公告", "开源", "社区", "隐私政策", "公开信息"]

struct OnboardingScreenSpec: Equatable {
    var pageCount: Int = ONBOARDING_PAGE_TITLES.count
    var currentPage: Int
    var isLastPage: Bool
    var canSkip: Bool
    var canGoBack: Bool
    var appliesNavigationBarPadding: Bool = true
    var animatesPageChange: Bool
}

func resolveOnboardingScreenSpec(currentPage: Int, componentMotionEnabled: Bool, reduceMotion: Bool) -> OnboardingScreenSpec {
    let count = ONBOARDING_PAGE_TITLES.count
    let page = min(max(currentPage, 0), count - 1)
    return OnboardingScreenSpec(currentPage: page, isLastPage: page == count - 1, canSkip: page < count - 1, canGoBack: page > 0, animatesPageChange: componentMotionEnabled && !reduceMotion)
}

func resolveOnboardingNextPage(currentPage: Int) -> Int { min(max(currentPage, 0) + 1, ONBOARDING_PAGE_TITLES.count - 1) }
func shouldFinishOnboardingOnLastPageNext(currentPage: Int) -> Bool { currentPage >= ONBOARDING_PAGE_TITLES.count - 1 }