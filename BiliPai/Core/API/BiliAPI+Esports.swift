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

    /// 比赛详情（上游 getMatchInfo）
    func matchInfo(cid: Int) async throws -> MatchInfoContest? {
        let data: MatchInfoData = try await transport.request("/x/esports/match/info", params: [
            ("cid", "\(cid)"), ("platform", "2")
        ])
        return data.contest
    }
}
