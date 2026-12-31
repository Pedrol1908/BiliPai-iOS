import Foundation

/// 上游 CourseNavigationPolicy.kt 的 Swift 对照：从课程/番剧链接解析 seasonId 与 epId。
struct CourseNavigationTarget: Equatable {
    let seasonId: Int64
    let epId: Int64

    init(seasonId: Int64, epId: Int64 = 0) {
        self.seasonId = seasonId
        self.epId = epId
    }
}

enum CourseNavigationPolicy {
    private static let seasonRegex = try! NSRegularExpression(pattern: "(?:ss|season/|season_id=)([0-9]+)")
    private static let episodeRegex = try! NSRegularExpression(pattern: "(?:ep|ep/|ep_id=)([0-9]+)")

    private static func firstNumber(in text: String, regex: NSRegularExpression) -> Int64? {
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        guard let match = regex.firstMatch(in: text, range: range), match.numberOfRanges > 1 else { return nil }
        return Int64(ns.substring(with: match.range(at: 1)))
    }

    static func parseCourseNavigation(_ url: String) -> CourseNavigationTarget? {
        guard !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let seasonId = firstNumber(in: url, regex: seasonRegex)
        let epId = firstNumber(in: url, regex: episodeRegex)
        if let seasonId, seasonId > 0 {
            return CourseNavigationTarget(seasonId: seasonId, epId: epId ?? 0)
        }
        if let epId, epId > 0 {
            return CourseNavigationTarget(seasonId: 0, epId: epId)
        }
        return nil
    }
}
