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

// MARK: - 赛季 / 系列赛 / 积分榜（适配上游 LiveMatchSeason / LiveMatchStanding）
struct EsportsSeasonInfo: Codable, Identifiable {
    let id: FlexibleInt?
    let title: String?
    let subTitle: String?
    let logo: String?
    let stime: FlexibleInt?
    let etime: FlexibleInt?
}

struct EsportsSeries: Codable {
    let id: FlexibleInt?
    let parentTitle: String?
    let childTitle: String?
    let startTime: FlexibleInt?
    let endTime: FlexibleInt?
    let description: String?
}

struct EsportsStandingTeam: Codable, Identifiable {
    var id: Int { teamId?.value ?? 0 }
    let teamId: FlexibleInt?
    let teamName: String?
    let iconUrl: String?
    let winTimes: FlexibleInt?
    let loseTimes: FlexibleInt?
    let tieTimes: FlexibleInt?
    let score: FlexibleInt?
    let rank: FlexibleInt?
    var iconURL: String? { EsportsURL.image(iconUrl) }
}

struct EsportsPoint: Codable {
    let seasonId: FlexibleInt?
    let seriesId: FlexibleInt?
    let useTeamGroup: Bool?
    let totalTeams: [EsportsStandingTeam]?
}

struct EsportsSeriesEntry: Codable, Identifiable {
    var id: Int { series?.id?.value ?? 0 }
    let series: EsportsSeries?
    let point: EsportsPoint?
}

struct EsportsSeasonDetail: Codable {
    let season: EsportsSeasonInfo?
    let list: [EsportsSeriesEntry]?
}

struct FlexibleBool: Codable, Hashable {
    let value: Bool
    init(_ v: Bool = false) { value = v }
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let b = try? c.decode(Bool.self) { value = b }
        else if let i = try? c.decode(Int.self) { value = i != 0 }
        else if let s = try? c.decode(String.self) { value = s == "1" || s.lowercased() == "true" }
        else { value = false }
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(value)
    }
}

// MARK: - 选手评分（适配上游 getLiveMatchGrades / LiveMatchPlayerGrade）
struct EsportsPlayerGrade: Codable, Identifiable {
    var id: String {
        if let g = gradeId, !g.isEmpty { return g }
        return "p-\(playerId?.value ?? 0)-\(nickname ?? "")"
    }
    let gradeId: String?
    let isGrade: FlexibleBool?
    /// 上游字段 user_grade（convertFromSnakeCase 解码为 userGrade）
    let userGrade: FlexibleInt?
    let gradeDistribution: [String]?
    let playerId: FlexibleInt?
    let nickname: String?
    let portrait: String?
    let position: String?
    let avgGrade: String?
    let gradeUsers: FlexibleInt?
    let kill: FlexibleInt?
    let death: FlexibleInt?
    let assist: FlexibleInt?
    var rated: Bool { isGrade?.value ?? false }
    var userScore: Int? { userGrade?.value }
    var portraitURL: String? { EsportsURL.image(portrait) }

    /// 提交成功后立即回显个人评分（对应上游 withConfirmedRating）
    func confirmed(score: Int) -> EsportsPlayerGrade {
        EsportsPlayerGrade(gradeId: gradeId, isGrade: FlexibleBool(true), userGrade: FlexibleInt(score), gradeDistribution: gradeDistribution, playerId: playerId, nickname: nickname, portrait: portrait, position: position, avgGrade: avgGrade, gradeUsers: gradeUsers, kill: kill, death: death, assist: assist)
    }
}

struct EsportsGradeTeam: Codable {
    let name: String?
    let playerGradeDetail: [EsportsPlayerGrade]?
}

struct EsportsGrades: Codable {
    let aid: FlexibleInt?
    let teams: [EsportsGradeTeam]?
    let homeTeam: EsportsGradeTeam?
    let awayTeam: EsportsGradeTeam?
    let currentBo: FlexibleInt?
    let replayUrl: String?
    let liveRoom: FlexibleInt?
}