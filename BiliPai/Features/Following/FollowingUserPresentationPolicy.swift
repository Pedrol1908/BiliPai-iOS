import Foundation

/// 上游 FollowingUserPresentationPolicy.kt 的 Swift 对照：关注时间标签与认证徽章展示。
struct FollowingOfficialVerify: Equatable {
    var type: Int = 0
    var desc: String = ""
}

enum FollowingOfficialVerifyBadgeTone: Equatable {
    case personal, organization
}

struct FollowingOfficialVerifyBadge: Equatable {
    let label: String
    let tone: FollowingOfficialVerifyBadgeTone
}

enum FollowingUserPresentationPolicy {
    static func resolveFollowingOfficialVerifyBadge(officialVerify: FollowingOfficialVerify) -> FollowingOfficialVerifyBadge? {
        if officialVerify.type == 0 { return nil }
        let desc = officialVerify.desc.trimmingCharacters(in: .whitespacesAndNewlines)
        let tone: FollowingOfficialVerifyBadgeTone = officialVerify.type == 1 ? .personal : .organization
        let label = desc.isEmpty ? (officialVerify.type == 1 ? "个人认证" : "机构认证") : officialVerify.desc
        return FollowingOfficialVerifyBadge(label: label, tone: tone)
    }

    static func formatFollowingSinceLabel(mtimeSeconds: Int64, zoneId: TimeZone = .current) -> String {
        if mtimeSeconds <= 0 { return "" }
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = zoneId
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: Date(timeIntervalSince1970: TimeInterval(mtimeSeconds)))
        return "关注于 " + dateString
    }
}