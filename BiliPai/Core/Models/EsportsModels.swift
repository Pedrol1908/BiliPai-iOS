import Foundation

// MARK: - 电竞赛事（适配上游 matchinfo / LiveMatch）
struct EsportsGame: Codable, Identifiable {
    let id: FlexibleInt?
    let name: String?
}

struct EsportsTeam: Codable {
    let id: FlexibleInt?
    let icon: String?
    let name: String?
    var iconURL: String? { EsportsURL.image(icon) }
}

struct EsportsSeason: Codable {
    let id: FlexibleInt?
    let title: String?
}

struct EsportsContest: Codable, Identifiable {
    let id: FlexibleInt?
    let startTime: FlexibleInt?
    let endTime: FlexibleInt?
    let gameStage: String?
    let liveRoom: FlexibleInt?
    let playBack: String?
    let seasonId: FlexibleInt?
    let contestStatus: FlexibleInt?
    let home: EsportsTeam?
    let away: EsportsTeam?
    let homeScore: FlexibleInt?
    let awayScore: FlexibleInt?
    let season: EsportsSeason?

    var cid: Int { id?.value ?? 0 }
    var statusText: String {
        switch contestStatus?.value ?? 0 {
        case 0: return "未开始"
        case 1, 2: return "进行中"
        case 3: return "已结束"
        default: return "进行中"
        }
    }
}

struct EsportsPage: Codable {
    let num: FlexibleInt?
    let size: FlexibleInt?
    let total: FlexibleInt?
}

struct EsportsScheduleData: Codable {
    let page: EsportsPage?
    let contests: [EsportsContest]?
}

struct MatchInfoTeam: Codable {
    let title: String?
    let logo: String?
    let logoFull: String?
    var iconURL: String? { EsportsURL.image(logoFull ?? logo) }
}

struct MatchInfoContest: Codable {
    let id: FlexibleInt?
    let gameStage: String?
    let stime: FlexibleInt?
    let homeScore: FlexibleInt?
    let awayScore: FlexibleInt?
    let liveRoom: FlexibleInt?
    let contestStatus: FlexibleInt?
    let playback: String?
    let homeTeam: MatchInfoTeam?
    let awayTeam: MatchInfoTeam?
    let season: EsportsSeason?
}

struct MatchInfoData: Codable {
    let contest: MatchInfoContest?
}

enum EsportsURL {
    static func image(_ path: String?) -> String? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("http") { return path }
        if path.hasPrefix("//") { return "https:" + path }
        if path.hasPrefix("/") { return "https://i0.hdslb.com" + path }
        return nil
    }
}