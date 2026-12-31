import Foundation

/// 上游 MyFollowPolicy.kt 的 Swift 对照：我的追番类型、请求类型与各列表项稳定 key。
let MY_FOLLOW_TYPE_BANGUMI = 1
let MY_FOLLOW_TYPE_CINEMA = 2

struct MyFollowIndexItem: Equatable {
    var seasonId: Int64 = 0
    var mediaId: Int64 = 0
    var newEpisodeId: Int64?
    var title: String = ""
    var cover: String = ""
}

struct MyFollowSearchEpisode: Equatable {
    var id: Int64 = 0
}

struct MyFollowSearchItem: Equatable {
    var seasonId: Int64 = 0
    var pgcSeasonId: Int64 = 0
    var mediaId: Int64 = 0
    var episodes: [MyFollowSearchEpisode]?
    var gotoUrl: String = ""
    var orgTitle: String = ""
    var title: String = ""
}

enum MyFollowPolicy {
    static func defaultMyFollowTypeForSeasonType(seasonType: Int) -> Int {
        // BangumiType.ANIME = 1, GUOCHUANG = 4
        (seasonType == 1 || seasonType == 4) ? MY_FOLLOW_TYPE_BANGUMI : MY_FOLLOW_TYPE_CINEMA
    }

    static func resolveMyFollowRequestType(requestedType: Int?, currentType: Int) -> Int {
        requestedType ?? currentType
    }

    /// 与 Kotlin String.hashCode 对齐的稳定哈希，避免 Swift hashValue 每次启动变化。
    static func stableStringHash(_ value: String) -> Int {
        var h: Int32 = 0
        for unit in value.utf16 {
            h = 31 &* h &+ Int32(unit)
        }
        return Int(h)
    }

    static func resolveMyFollowItemBusinessKey(_ item: FollowBangumiItem) -> String {
        let seasonId = item.seasonId?.value ?? 0
        let mediaId = item.mediaId?.value ?? 0
        let firstEp = item.firstEp?.value ?? 0
        let url = item.url ?? ""
        let title = item.title ?? ""
        if seasonId > 0 { return "season_" + String(seasonId) }
        if mediaId > 0 { return "media_" + String(mediaId) }
        if firstEp > 0 { return "ep_" + String(firstEp) }
        if !url.isEmpty { return "url_" + String(stableStringHash(url)) }
        if !title.isEmpty { return "title_" + String(stableStringHash(title)) }
        return "unknown"
    }

    static func resolveMyFollowItemLazyKey(index: Int, item: FollowBangumiItem) -> String {
        "my_follow_" + resolveMyFollowItemBusinessKey(item) + "_" + String(index)
    }

    static func resolveBangumiIndexItemBusinessKey(_ item: MyFollowIndexItem) -> String {
        if item.seasonId > 0 { return "season_" + String(item.seasonId) }
        if item.mediaId > 0 { return "media_" + String(item.mediaId) }
        if let episodeId = item.newEpisodeId, episodeId > 0 { return "ep_" + String(episodeId) }
        if !item.title.isEmpty { return "title_" + String(stableStringHash(item.title)) }
        if !item.cover.isEmpty { return "cover_" + String(stableStringHash(item.cover)) }
        return "unknown"
    }

    static func resolveBangumiIndexItemLazyKey(index: Int, item: MyFollowIndexItem) -> String {
        "bangumi_index_" + resolveBangumiIndexItemBusinessKey(item) + "_" + String(index)
    }

    static func resolveBangumiSearchItemBusinessKey(_ item: MyFollowSearchItem) -> String {
        if item.seasonId > 0 { return "season_" + String(item.seasonId) }
        if item.pgcSeasonId > 0 { return "season_" + String(item.pgcSeasonId) }
        if item.mediaId > 0 { return "media_" + String(item.mediaId) }
        if let episode = item.episodes?.first(where: { $0.id > 0 }) { return "ep_" + String(episode.id) }
        if !item.gotoUrl.isEmpty { return "url_" + String(stableStringHash(item.gotoUrl)) }
        if !item.orgTitle.isEmpty { return "org_title_" + String(stableStringHash(item.orgTitle)) }
        if !item.title.isEmpty { return "title_" + String(stableStringHash(item.title)) }
        return "unknown"
    }

    static func resolveBangumiSearchItemLazyKey(index: Int, item: MyFollowSearchItem) -> String {
        "bangumi_search_" + resolveBangumiSearchItemBusinessKey(item) + "_" + String(index)
    }

    static func resolveTimelineEpisodeLazyKey(index: Int, episode: TimelineEpisode) -> String {
        let episodeId = episode.episodeId?.value ?? 0
        let seasonId = episode.seasonId?.value ?? 0
        let pubTs = episode.pubTs?.value ?? 0
        let pubIndex = episode.pubIndex ?? ""
        let title = episode.title ?? ""
        let businessKey: String
        if episodeId > 0 {
            businessKey = "episode_" + String(episodeId)
        } else if seasonId > 0 {
            businessKey = "season_" + String(seasonId)
        } else if pubTs > 0 && !pubIndex.isEmpty {
            businessKey = "pub_" + String(pubTs) + "_" + String(stableStringHash(pubIndex))
        } else if !title.isEmpty {
            businessKey = "title_" + String(stableStringHash(title))
        } else {
            businessKey = "unknown"
        }
        return "bangumi_timeline_" + businessKey + "_" + String(index)
    }
}