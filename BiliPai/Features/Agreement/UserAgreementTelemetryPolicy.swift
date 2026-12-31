import Foundation

/// 上游 UserAgreementTelemetryPolicy.kt 的 Swift 对照。
/// iOS 版本当前不上传遥测数据；本类型只负责首启偏好读取与状态持久化。
struct UserAgreementTelemetryChoice: Codable, Equatable {
    var crashTrackingEnabled: Bool
    var analyticsEnabled: Bool
}

enum UserAgreementTelemetryPolicy {
    static let crashKey = "bilipai.agreement.crashTrackingEnabled"
    static let analyticsKey = "bilipai.agreement.analyticsEnabled"
    static let crashConsentShownKey = "bilipai.agreement.crashConsentShown"
    static let defaultCrashTracking = false
    static let defaultAnalytics = false

    static func resolveInitialChoice(storedCrashTracking: Bool?, storedAnalytics: Bool?, defaultCrashTracking: Bool? = nil, defaultAnalytics: Bool? = nil) -> UserAgreementTelemetryChoice {
        let crashDefault = defaultCrashTracking ?? Self.defaultCrashTracking
        let analyticsDefault = defaultAnalytics ?? Self.defaultAnalytics
        return UserAgreementTelemetryChoice(
            crashTrackingEnabled: storedCrashTracking ?? crashDefault,
            analyticsEnabled: storedAnalytics ?? analyticsDefault
        )
    }

    static func initialChoice(defaults: UserDefaults = .standard) -> UserAgreementTelemetryChoice {
        let crash = defaults.object(forKey: crashKey) as? Bool
        let analytics = defaults.object(forKey: analyticsKey) as? Bool
        return resolveInitialChoice(storedCrashTracking: crash, storedAnalytics: analytics)
    }

    static func shouldEnableStartupTelemetry(agreementAccepted: Bool, preferenceEnabled: Bool) -> Bool {
        agreementAccepted && preferenceEnabled
    }

    static func save(_ choice: UserAgreementTelemetryChoice, defaults: UserDefaults = .standard) {
        defaults.set(choice.crashTrackingEnabled, forKey: crashKey)
        defaults.set(choice.analyticsEnabled, forKey: analyticsKey)
        defaults.set(true, forKey: crashConsentShownKey)
    }
}
