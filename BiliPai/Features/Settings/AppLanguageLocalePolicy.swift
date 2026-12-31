import Foundation

/// 上游 AppLanguageLocalePolicy.kt 的 Swift 对照：应用语言 locale 标签解析与应用。
enum AppLanguageLocalePolicy {
    static func resolveLanguageTags(_ appLanguage: AppLanguage) -> [String] {
        appLanguage.localeTags
    }

    static func applyAppLanguage(_ appLanguage: AppLanguage) {
        let tags = resolveLanguageTags(appLanguage)
        if tags.isEmpty {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.set(tags, forKey: "AppleLanguages")
        }
    }

    static func applyStoredAppLanguageOnStartup(_ appLanguage: AppLanguage) {
        if AppLanguage.shouldApplyStoredAppLanguageOnStartup(appLanguage) {
            applyAppLanguage(appLanguage)
        }
    }
}
