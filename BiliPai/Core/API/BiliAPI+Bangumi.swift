import Foundation

extension BiliAPI {
    func bangumiSeason(seasonID: Int) async throws -> BangumiSeasonDetail {
        let payload: BangumiSeasonPayload = try await transport.request("/pgc/view/web/season", params: [
            ("season_id", "\(seasonID)")
        ])
        guard let detail = payload.result else { throw BiliError.decoding("番剧详情为空") }
        return detail
    }

    func followBangumi(seasonID: Int, follow: Bool) async throws -> EmptyPayload {
        let path = follow ? "/pgc/web/follow/add" : "/pgc/web/follow/del"
        return try await transport.postForm(path, params: [
            ("season_id", "\(seasonID)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }
}