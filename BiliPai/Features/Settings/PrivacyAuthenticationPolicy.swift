import Foundation

/// 上游 PrivacyAuthenticationPolicy.kt 的 Swift 对照：隐私页面认证原因、请求/结果与受保护路由判定。
struct PrivacyNavigationTarget: Equatable { let routeBase: String; var seasonSeriesType: String? = nil }
enum PrivacyAuthenticationReason: Equatable {
    case openPrivacyContent, changePrivacyLock
    var title: String { self == .openPrivacyContent ? "解锁隐私内容" : "更改隐私验证设置" }
    var subtitle: String { "使用指纹、人脸或锁屏密码继续" }
}
struct PrivacyAuthenticationRequest: Equatable { let reason: PrivacyAuthenticationReason }
enum PrivacyAuthenticationResult: Equatable { case success; case failure(message: String) }

enum PrivacyAuthenticationPolicy {
    static func shouldRequirePrivacyAuthentication(privacyAuthenticationEnabled: Bool, privacySessionUnlocked: Bool, target: PrivacyNavigationTarget) -> Bool {
        privacyAuthenticationEnabled && !privacySessionUnlocked && isPrivacyProtectedNavigationTarget(target: target)
    }

    static func isPrivacyProtectedNavigationTarget(target: PrivacyNavigationTarget) -> Bool {
        switch target.routeBase {
        case "search", "search_trending", "history", "favorite", "watch_later", "download_list", "offline_video", "inbox", "message/reply_me", "message/at_me", "message/like_me", "message/system_notice", "chat":
            return true
        case "season_series_detail":
            return target.seasonSeriesType == "favorite" || target.seasonSeriesType == "favorite_season"
        default: return false
        }
    }
}