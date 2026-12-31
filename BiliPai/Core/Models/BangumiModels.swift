import Foundation

struct BangumiRating: Codable {
    let score: FlexibleInt?
    let count: FlexibleInt?
}

struct BangumiEpisode: Codable, Identifiable {
    var id: Int { epId?.value ?? cid?.value ?? 0 }
    let epId: FlexibleInt?
    let aid: FlexibleInt?
    let bvid: String?
    let cid: FlexibleInt?
    let title: String?
    let longTitle: String?
    let cover: String?
    let duration: FlexibleInt?
    let badge: String?
    let badgeType: FlexibleInt?
    let status: FlexibleInt?

    var displayTitle: String {
        if let long = longTitle, !long.isEmpty { return long }
        return title ?? "第\(epId?.value ?? 0)话"
    }
}

struct BangumiSeasonInfo: Codable, Identifiable {
    var id: Int { seasonId?.value ?? 0 }
    let seasonId: FlexibleInt?
    let seasonTitle: String?
    let title: String?
    let cover: String?
    let badge: String?
    let isNew: FlexibleInt?

    var displayTitle: String {
        if let t = seasonTitle, !t.isEmpty { return t }
        if let t = title, !t.isEmpty { return t }
        return "第\(id)季"
    }
}

struct BangumiStat: Codable {
    let views: FlexibleInt?
    let danmakus: FlexibleInt?
    let favorites: FlexibleInt?
    let favorite: FlexibleInt?
    let coins: FlexibleInt?
    let likes: FlexibleInt?
    let reply: FlexibleInt?
    let share: FlexibleInt?
}

struct BangumiArea: Codable, Identifiable {
    var id: Int { areaId?.value ?? 0 }
    let areaId: FlexibleInt?
    let name: String?

    enum CodingKeys: String, CodingKey {
        case areaId = "id"
        case name
    }
}

struct BangumiSeasonDetail: Codable {
    let seasonId: FlexibleInt?
    let mediaId: FlexibleInt?
    let title: String?
    let cover: String?
    let evaluate: String?
    let rating: BangumiRating?
    let total: FlexibleInt?
    let isFollow: FlexibleInt?
    let episodes: [BangumiEpisode]?
    let seasons: [BangumiSeasonInfo]?
    let stat: BangumiStat?
    let areas: [BangumiArea]?
    let styles: [String]?
    let actors: String?
    let staff: String?
    let seasonTitle: String?
    let seasonTypeName: String?
}

struct BangumiSeasonPayload: Codable {
    let result: BangumiSeasonDetail?
}

struct BangumiPlayPayload: Codable {
    let code: Int?
    let message: String?
    let result: PlaybackSource?
}

struct TimelineEpisode: Codable, Identifiable {
    var id: Int { seasonId?.value ?? episodeId?.value ?? 0 }
    let seasonId: FlexibleInt?
    let episodeId: FlexibleInt?
    let title: String?
    let cover: String?
    let pubIndex: String?
    let pubTs: FlexibleInt?
}

struct TimelineDay: Codable, Identifiable {
    var id: String { date ?? UUID().uuidString }
    let date: String?
    let dayOfWeek: FlexibleInt?
    let episodes: [TimelineEpisode]?
}

struct TimelinePayload: Codable {
    let result: [TimelineDay]?
}