import Foundation

extension BiliAPI {
    func bangumiSeason(seasonID: Int) async throws -> BangumiSeasonDetail {
        let payload: BangumiSeasonPayload = try await transport.request("/pgc/view/web/season", params: [
            ("season_id", "\(seasonID)")
        ])
        guard let detail = payload.result else { throw BiliError.decoding("番剧详情为空") }
        return detail
    }

    func bangumiTimeline() async throws -> [TimelineDay] {
        let payload: TimelinePayload = try await transport.request("/pgc/web/timeline", params: [
            ("types", "1"), ("before", "6"), ("after", "6")
        ])
        return payload.result ?? []
    }

    func followBangumi(seasonID: Int, follow: Bool) async throws -> EmptyPayload {
        let path = follow ? "/pgc/web/follow/add" : "/pgc/web/follow/del"
        return try await transport.postForm(path, params: [
            ("season_id", "\(seasonID)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }
}