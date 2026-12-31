import Foundation

/// 上游 onboarding/UserAgreementPolicy.kt 的 Swift 对照：使用约定条款与确认条件。
enum UserAgreementClause: String, CaseIterable, Identifiable {
    case openSourceFree, noDomesticPromo, feedbackWithLogs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .openSourceFree: return "开源免费"
        case .noDomesticPromo: return "禁止国内平台宣传"
        case .feedbackWithLogs: return "反馈须附日志与截图"
        }
    }

    var body: String {
        switch self {
        case .openSourceFree: return "本应用为开源免费项目，仅供学习与交流，不提供商业服务，也与哔哩哔哩官方无关。"
        case .noDomesticPromo: return "请勿在国内平台（如微信、微博、B 站、小红书、应用商店评论等）宣传、引流或二次分发本应用。"
        case .feedbackWithLogs: return "反馈问题请附带日志与相关截图，否则维护者可能无法复现与处理。"
        }
    }
}

struct UserAgreementChannelLink: Equatable {
    let label: String
    let url: String
}

enum UserAgreementPolicy {
    static func introText() -> String { "进入应用前，请阅读并勾选以下使用约定。" }
    static func clauseList() -> [UserAgreementClause] { UserAgreementClause.allCases }

    static func channelLinks(telegramChannelUrl: String, telegramGroupUrl: String, githubUrl: String) -> [UserAgreementChannelLink] {
        [
            UserAgreementChannelLink(label: "Telegram 频道", url: telegramChannelUrl),
            UserAgreementChannelLink(label: "Telegram 交流群", url: telegramGroupUrl),
            UserAgreementChannelLink(label: "开源地址", url: githubUrl)
        ]
    }

    static func canAcknowledge(checkedClauses: [UserAgreementClause: Bool]) -> Bool {
        UserAgreementClause.allCases.allSatisfy { checkedClauses[$0] == true }
    }

    static func canAcknowledge(openSourceFreeChecked: Bool, noDomesticPromoChecked: Bool, feedbackWithLogsChecked: Bool) -> Bool {
        openSourceFreeChecked && noDomesticPromoChecked && feedbackWithLogsChecked
    }
}
