import Foundation

/// 上游 DynamicArchiveBadgePolicy.kt 的 Swift 对照：动态视频卡片角标文案。
enum DynamicArchiveBadgePolicy {
    static func resolveDynamicArchiveBadgeLabel(isChargingExclusive: Bool, badgeText: String?) -> String? {
        if isChargingExclusive { return "充电专属" }
        let trimmed = badgeText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if trimmed.isEmpty || trimmed == "投稿视频" { return nil }
        return trimmed
    }
}