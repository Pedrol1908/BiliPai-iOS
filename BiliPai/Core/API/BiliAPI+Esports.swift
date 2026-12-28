import Foundation

extension BiliAPI {
    /// 赛事游戏列表（上游 getLiveMatchGames）
    func esportsGames() async throws -> [EsportsGame] {
        try await transport.request("/x/esports/match/search/game/list")
    }

    /// 赛事赛程（上游 getLiveMatchSchedule）
    func esportsSchedule(gameID: Int, startTime: Int, endTime: Int, page: Int = 1) async throws -> EsportsScheduleData {
        try await transport.request("/x/esports/match/search/list", params: [
            ("gid", "\(gameID)"), ("stime", "\(startTime)"), ("etime", "\(endTime)"),
            ("pn", "\(page)"), ("ps", "30")
        ])
    }

    /// 赛季列表（上游 getLiveMatchSeasons）
    func esportsSeasons(gameID: Int) async throws -> [EsportsSeasonInfo] {
        try await transport.request("/x/esports/match/search/filter", params: [("gid", "\(gameID)")])
    }

    /// 赛季系列赛与积分榜（上游 getLiveMatchSeason）
    func esportsSeasonDetail(seasonID: Int) async throws -> EsportsSeasonDetail {
        try await transport.request("/x/esports/season/series/match/list", params: [("sid", "\(seasonID)")])
    }

    /// 选手评分数据（上游 getLiveMatchGrades）
    func matchGrades(cid: Int, bo: Int = 1) async throws -> EsportsGrades {
        try await transport.request("/x/esports/grade/info", params: [("cid", "\(cid)"), ("bo", "\(bo)")])
    }

    /// 提交选手评分（上游 liveMatchGradeFields：POST x/esports/grade/player）
    func submitMatchGrade(cid: Int, bo: Int, playerID: Int, score: Int) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("/x/esports/grade/player", params: [
            ("cid", "\(cid)"), ("bo", "\(bo)"), ("player_id", "\(playerID)"), ("score", "\(score)"), ("csrf", csrf)
        ])
    }

    /// 带评论的选手评分（上游 liveMatchGradeCommentFields：POST x/v2/reply/add）
    func submitMatchGradeComment(aid: Int, gradeID: String, score: Int, message: String) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("/x/v2/reply/add", params: [
            ("oid", "\(aid)"), ("type", "1"), ("plat", "1"), ("message", message.trimmingCharacters(in: .whitespacesAndNewlines)),
            ("grade_id", gradeID), ("grade_score", "\(score)"), ("csrf", csrf)
        ])
    }

    /// 比赛详情（上游 getMatchInfo）
    func matchInfo(cid: Int) async throws -> MatchInfoContest? {
        let data: MatchInfoData = try await transport.request("/x/esports/match/info", params: [
            ("cid", "\(cid)"), ("platform", "2")
        ])
        return data.contest
    }
}
