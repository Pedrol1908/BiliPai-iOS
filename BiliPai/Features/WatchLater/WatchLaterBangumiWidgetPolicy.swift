import Foundation

/// 上游 widget/WatchLaterBangumiWidgetPolicy.kt 的 Swift 对照：稍后再看/番剧桌面微件标签、时间线映射、空态文案与并发发布决策。
enum WatchLaterBangumiWidgetTab: String, CaseIterable, Equatable {
    case watchLater = "watch_later"
    case bangumi = "bangumi"

    var storageKey: String { rawValue }

    static func fromKey(_ raw: String?) -> WatchLaterBangumiWidgetTab {
        allCases.first { $0.storageKey == raw } ?? .watchLater
    }
}

struct WidgetFeedItem: Equatable, Identifiable {
    let id: Int64
    let title: String
    let subtitle: String
    let targetRoute: String
}

struct WidgetTimelineEpisode: Equatable {
    let seasonId: Int64
    let episodeId: Int64
    let title: String
    let pubTime: String
    let pubIndex: String

    init(seasonId: Int64, episodeId: Int64, title: String, pubTime: String = "", pubIndex: String = "") {
        self.seasonId = seasonId
        self.episodeId = episodeId
        self.title = title
        self.pubTime = pubTime
        self.pubIndex = pubIndex
    }
}

struct WidgetTimelineDay: Equatable {
    let isToday: Int
    let episodes: [WidgetTimelineEpisode]

    init(isToday: Int = 0, episodes: [WidgetTimelineEpisode] = []) {
        self.isToday = isToday
        self.episodes = episodes
    }
}

func mapBangumiTimelineToWidgetItems(days: [WidgetTimelineDay], maxItems: Int = 10) -> [WidgetFeedItem] {
    guard let today = days.first(where: { $0.isToday == 1 }) ?? days.first else { return [] }
    let filtered = today.episodes.filter { episode in
        episode.seasonId > 0 && !episode.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    return Array(filtered.prefix(max(maxItems, 1))).map { episode in
        let parts = [episode.pubTime, episode.pubIndex]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let subtitle = parts.isEmpty ? "今日更新" : parts.joined(separator: " · ")
        let itemId = episode.episodeId > 0 ? episode.episodeId : episode.seasonId
        let trimmedTitle = episode.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let route = "bilibili://bangumi/season/\(episode.seasonId)?episodeId=\(episode.episodeId)"
        return WidgetFeedItem(id: itemId, title: trimmedTitle, subtitle: subtitle, targetRoute: route)
    }
}

func resolveWidgetEmptyStateMessage(tab: WatchLaterBangumiWidgetTab, libraryProtected: Bool, isLoggedIn: Bool, loadFailed: Bool) -> String {
    if tab == .watchLater && libraryProtected { return "已开启隐私验证，请在应用内查看" }
    if tab == .watchLater && !isLoggedIn { return "登录后即可查看稍后再看" }
    if loadFailed { return "加载失败，点击右上角重试" }
    if tab == .watchLater { return "稍后再看为空" }
    return "今日暂无番剧更新"
}

struct WidgetPublishSnapshot: Equatable {
    let tab: WatchLaterBangumiWidgetTab
    let libraryProtected: Bool
    let isLoggedIn: Bool
    let accountIdentity: String?
}

enum WidgetPublishDecision: Equatable {
    case applyFetched, applyEmptyProtected, dropStale
}

func resolveWidgetPublishDecision(requestGeneration: Int64, latestGeneration: Int64, started: WidgetPublishSnapshot, current: WidgetPublishSnapshot) -> WidgetPublishDecision {
    if requestGeneration != latestGeneration { return .dropStale }
    if current.tab != started.tab { return .dropStale }
    if started.tab == .watchLater {
        if current.libraryProtected || !current.isLoggedIn { return .applyEmptyProtected }
        if current.accountIdentity != started.accountIdentity { return .dropStale }
    }
    return .applyFetched
}