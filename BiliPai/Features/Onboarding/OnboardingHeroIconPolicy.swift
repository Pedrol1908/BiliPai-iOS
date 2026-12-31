import Foundation

/// 上游 OnboardingHeroIconPolicy.kt 的 Swift 对照：引导页主图标 key 归一化、默认回退与缩放。
struct OnboardingHeroIconSpec: Equatable {
    let iconKey: String
    let imageScale: Float
}

let DEFAULT_ONBOARDING_APP_ICON_KEY = "default"

enum OnboardingHeroIconPolicy {
    private static let defaultIconImageScale: Float = 1
    private static let normalIconImageScale: Float = 1

    static func resolveOnboardingHeroIconSpec(appIconKey: String, availableIconKeys: [String] = []) -> OnboardingHeroIconSpec {
        let trimmed = appIconKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedKey = trimmed.isEmpty ? DEFAULT_ONBOARDING_APP_ICON_KEY : appIconKey
        if normalizedKey == DEFAULT_ONBOARDING_APP_ICON_KEY || !availableIconKeys.contains(normalizedKey) {
            return OnboardingHeroIconSpec(iconKey: DEFAULT_ONBOARDING_APP_ICON_KEY, imageScale: defaultIconImageScale)
        }
        return OnboardingHeroIconSpec(iconKey: normalizedKey, imageScale: normalIconImageScale)
    }
}