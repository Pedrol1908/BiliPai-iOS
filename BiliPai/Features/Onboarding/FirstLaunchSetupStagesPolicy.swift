import Foundation

/// 上游 onboarding/FirstLaunchSetupStages.kt 的 Swift 对照：首次引导阶段（玻璃预览 4 项 HOME/DYNAMIC/HISTORY/PROFILE、主题模式顺序 FOLLOW_SYSTEM/LIGHT/DARK 与 5 个引导步骤）。
let ONBOARDING_GLASS_PREVIEW_ITEM_NAMES: [String] = ["HOME", "DYNAMIC", "HISTORY", "PROFILE"]
let THEME_MODE_ORDER: [String] = ["FOLLOW_SYSTEM", "LIGHT", "DARK"]

func onboardingSetupStageName(index: Int) -> String {
    switch index {
    case 0: return "THEME_PICKER"
    case 1: return "APPEARANCE_COLOR"
    case 2: return "LIQUID_GLASS"
    case 3: return "HOME_LAYOUT"
    default: return "COMPLETE"
    }
}

func nextOnboardingThemeModeSpec(_ current: String) -> String {
    guard let idx = THEME_MODE_ORDER.firstIndex(of: current) else { return THEME_MODE_ORDER[0] }
    return THEME_MODE_ORDER[(idx + 1) % THEME_MODE_ORDER.count]
}