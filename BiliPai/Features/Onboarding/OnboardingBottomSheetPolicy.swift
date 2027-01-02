import Foundation

/// 上游 onboarding/OnboardingBottomSheet.kt 的 Swift 对照：引导底部弹层（3 页轮播：欢迎/外观设置/播放设置、遮罩点击关闭与可重播标记）。
let ONBOARDING_PAGE_COUNT = 3

struct OnboardingBottomSheetSpec: Equatable {
    var visible: Bool
    var pageCount: Int = ONBOARDING_PAGE_COUNT
    var currentPage: Int
    var dismissOnScrimClick: Bool = true
    var isLastPage: Bool
    var isFirstPage: Bool
}

func resolveOnboardingBottomSheetSpec(visible: Bool, currentPage: Int) -> OnboardingBottomSheetSpec {
    let page = min(max(currentPage, 0), ONBOARDING_PAGE_COUNT - 1)
    return OnboardingBottomSheetSpec(visible: visible, currentPage: page, isLastPage: page == ONBOARDING_PAGE_COUNT - 1, isFirstPage: page == 0)
}

func onboardingPageKindName(index: Int) -> String {
    switch index {
    case 0: return "WELCOME"
    case 1: return "APPEARANCE"
    case 2: return "PLAYBACK"
    default: return "WELCOME"
    }
}