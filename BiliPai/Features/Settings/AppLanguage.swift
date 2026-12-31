import Foundation

/// 上游 AppLanguage.kt 的 Swift 对照：应用语言选项与重启提示。
enum AppLanguage: Int, CaseIterable, Identifiable {
    case followSystem = 0
    case simplifiedChinese = 1
    case traditionalChineseTaiwan = 2
    case english = 3

    var id: Int { rawValue }

    static func fromValue(_ value: Int) -> AppLanguage {
        resolveAppLanguagePreference(rawValue: value)
    }

    static func resolveAppLanguagePreference(rawValue: Int?) -> AppLanguage {
        guard let rawValue, let language = AppLanguage(rawValue: rawValue) else { return .followSystem }
        return language
    }

    var localeTags: [String] {
        switch self {
        case .followSystem: return []
        case .simplifiedChinese: return ["zh-CN"]
        case .traditionalChineseTaiwan: return ["zh-TW"]
        case .english: return ["en"]
        }
    }

    static func shouldPromptAppRestartForLanguageChange(current: AppLanguage, requested: AppLanguage) -> Bool {
        current != requested
    }

    static func shouldApplyStoredAppLanguageOnStartup(_ appLanguage: AppLanguage) -> Bool {
        appLanguage != .followSystem
    }

    static func persistAndApplyBeforeRestart(appLanguage: AppLanguage, persist: (AppLanguage) async -> Void, apply: (AppLanguage) -> Void, restart: () -> Void) async {
        await persist(appLanguage)
        apply(appLanguage)
        restart()
    }
}
