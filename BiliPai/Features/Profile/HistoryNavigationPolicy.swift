import Foundation

/// 上游 HistoryNavigationPolicy.kt 的 Swift 对照：历史卡业务类型/展示/整卡跳转目标与续播位置解析。
enum HistoryNavigationKind: Equatable {
    case video, pgc, cheese, live, article
}

struct HistoryNavVideoItem: Equatable {
    var id: Int64 = 0
    var bvid: String = ""
    var title: String = ""
    var ownerName: String = ""
    var ownerFace: String = ""
    var duration: Int = 0
    var articleId: Int64 = 0
}

struct HistoryNavigationItem: Equatable {
    var business: String = ""
    var video: HistoryNavVideoItem = HistoryNavVideoItem()
    var epid: Int64 = 0
    var seasonId: Int64 = 0
    var roomId: Int64 = 0
    var resumePositionMs: Int64 = 0
}

struct HistoryCardPresentation: Equatable {
    let videoItem: HistoryNavVideoItem
    let showUpBadge: Bool?
}

enum HistoryNavigationTarget: Equatable {
    case bangumiPlayer(seasonId: Int64, epId: Int64, resumePositionMs: Int64, isCourse: Bool)
    case bangumiDetail(seasonId: Int64)
    case live(roomId: String, title: String, uname: String)
    case articleDetail(articleId: Int64, title: String)
    case dynamicDetail(dynamicId: String)
}

enum HistoryNavigationPolicy {
    static func resolveHistoryNavigationKind(historyItem: HistoryNavigationItem?) -> HistoryNavigationKind {
        guard let business = historyItem?.business.lowercased() else { return .video }
        switch business {
        case "pgc": return .pgc
        case "cheese": return .cheese
        case "live": return .live
        case "article": return .article
        default: return .video
        }
    }

    static func resolveHistoryCardPresentation(historyItem: HistoryNavigationItem?) -> HistoryCardPresentation? {
        guard let historyItem = historyItem else { return nil }
        if historyItem.business.lowercased() == "pgc" {
            var video = historyItem.video
            if video.ownerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { video.ownerName = "番剧" }
            return HistoryCardPresentation(videoItem: video, showUpBadge: false)
        }
        return HistoryCardPresentation(videoItem: historyItem.video, showUpBadge: nil)
    }

    static func resolveHistoryResumePositionMs(_ item: HistoryNavigationItem) -> Int64 {
        max(item.resumePositionMs, 0)
    }

    static func resolveHistoryCardContainerTarget(_ item: HistoryNavigationItem) -> HistoryNavigationTarget? {
        let video = item.video
        switch item.business.lowercased() {
        case "pgc":
            if item.epid > 0 { return .bangumiPlayer(seasonId: 0, epId: item.epid, resumePositionMs: 0, isCourse: false) }
            if item.seasonId > 0 { return .bangumiDetail(seasonId: item.seasonId) }
            return nil
        case "cheese":
            if item.seasonId > 0 || item.epid > 0 { return .bangumiPlayer(seasonId: item.seasonId, epId: item.epid, resumePositionMs: resolveHistoryResumePositionMs(item), isCourse: true) }
            return nil
        case "live":
            if item.roomId > 0 { return .live(roomId: String(item.roomId), title: video.title, uname: video.ownerName) }
            return nil
        case "article":
            let articleId = video.articleId > 0 ? video.articleId : video.id
            if articleId <= 0 { return nil }
            if articleId >= 1_000_000_000_000_000 { return .dynamicDetail(dynamicId: String(articleId)) }
            return .articleDetail(articleId: articleId, title: video.title)
        default: return nil
        }
    }
}