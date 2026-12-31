import Foundation

/// 上游 MyFollowWatchInsightPolicy.kt 的 Swift 对照：我的追番观看进度洞察与平均进度估算。
struct MyFollowWatchInsightItem: Equatable {
    var progress: String = ""
    var total: Int = 0
    var newEpIndexShow: String?
    var badge: String = ""
}

extension MyFollowWatchInsightItem {
    init(item: FollowBangumiItem) {
        self.progress = item.progress ?? ""
        self.total = item.total?.value ?? 0
        self.newEpIndexShow = nil
        self.badge = item.badge ?? ""
    }
}

struct MyFollowWatchInsight: Equatable {
    let loadedCount: Int
    let inProgressCount: Int
    let completedCount: Int
    let notStartedCount: Int
    let updatedCount: Int
    let membershipOnlyCount: Int
    let averageProgressPercent: Int
    let estimatedWatchedEpisodes: Int
    let estimatedTotalEpisodes: Int
}

enum MyFollowWatchInsightPolicy {
    private static let watchingEpisodePattern = "看到第\\s*(\\d+)\\s*[话集]?"
    private static let watchingEpisodeFallbackPattern = "第\\s*(\\d+)\\s*[话集]"

    private static func firstGroup(_ pattern: String, in text: String) -> Int? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(location: 0, length: (text as NSString).length)
        guard let match = regex.firstMatch(in: text, range: range), match.numberOfRanges > 1,
              let groupRange = Range(match.range(at: 1), in: text) else { return nil }
        return Int(text[groupRange])
    }

    static func parseWatchedEpisodeFromProgress(_ progress: String) -> Int? {
        let normalized = progress.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return nil }
        if let direct = firstGroup(watchingEpisodePattern, in: normalized) { return direct }
        return firstGroup(watchingEpisodeFallbackPattern, in: normalized)
    }

    private static func isCompletedProgressText(_ progress: String) -> Bool {
        progress.contains("已看完") || progress.contains("看完")
    }

    static func buildMyFollowWatchInsight(items: [MyFollowWatchInsightItem]) -> MyFollowWatchInsight {
        if items.isEmpty {
            return MyFollowWatchInsight(loadedCount: 0, inProgressCount: 0, completedCount: 0, notStartedCount: 0, updatedCount: 0, membershipOnlyCount: 0, averageProgressPercent: 0, estimatedWatchedEpisodes: 0, estimatedTotalEpisodes: 0)
        }
        var inProgress = 0
        var completed = 0
        var notStarted = 0
        var updated = 0
        var membershipOnly = 0
        var watchedEpisodes = 0
        var totalEpisodes = 0
        var ratioSum: Float = 0
        var ratioCount = 0
        for item in items {
            let progressText = item.progress.trimmingCharacters(in: .whitespacesAndNewlines)
            let total = max(0, item.total)
            let parsedEpisode = parseWatchedEpisodeFromProgress(progressText)
            let completedByText = isCompletedProgressText(progressText)
            let completedByEpisode = total > 0 && parsedEpisode != nil && parsedEpisode! >= total
            let isCompleted = completedByText || completedByEpisode
            let isInProgress = !isCompleted && (parsedEpisode ?? 0) > 0
            if isCompleted { completed += 1 } else if isInProgress { inProgress += 1 } else { notStarted += 1 }
            if item.newEpIndexShow?.contains("更新") == true { updated += 1 }
            if item.badge.contains("会员") { membershipOnly += 1 }
            if total > 0 {
                let watched: Int
                if isCompleted { watched = total }
                else if let episode = parsedEpisode { watched = min(max(episode, 0), total) }
                else { watched = 0 }
                watchedEpisodes += watched
                totalEpisodes += total
                ratioSum += Float(watched) / Float(total)
                ratioCount += 1
            }
        }
        let averagePercent: Int
        if ratioCount == 0 { averagePercent = 0 }
        else { averagePercent = min(max(Int((ratioSum / Float(ratioCount) * 100).rounded()), 0), 100) }
        return MyFollowWatchInsight(loadedCount: items.count, inProgressCount: inProgress, completedCount: completed, notStartedCount: notStarted, updatedCount: updated, membershipOnlyCount: membershipOnly, averageProgressPercent: averagePercent, estimatedWatchedEpisodes: watchedEpisodes, estimatedTotalEpisodes: totalEpisodes)
    }
}