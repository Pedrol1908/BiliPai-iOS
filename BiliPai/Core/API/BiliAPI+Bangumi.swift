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

    /// 番剧播放地址（上游 PGC playurl：/pgc/player/web/playurl 返回 result 而非 data）
    func bangumiPlayback(epID: Int, cid: Int, quality: Int) async throws -> PlaybackSource {
        let data = try await transport.fetchData("/pgc/player/web/playurl", params: [
            ("ep_id", "\(epID)"), ("cid", "\(cid)"), ("qn", "\(quality)"),
            ("fnval", "4048"), ("fnver", "0"), ("fourk", "1")
        ])
        let payload: BangumiPlayPayload
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            payload = try decoder.decode(BangumiPlayPayload.self, from: data)
        }
        catch { throw BiliError.decoding(error.localizedDescription) }
        if let code = payload.code, code != 0 {
            throw BiliError.api(code: code, message: payload.message ?? "")
        }
        guard let result = payload.result else { throw BiliError.decoding("番剧播放地址为空") }
        return result
    }

    func followBangumi(seasonID: Int, follow: Bool) async throws -> EmptyPayload {
        let path = follow ? "/pgc/web/follow/add" : "/pgc/web/follow/del"
        return try await transport.postForm(path, params: [
            ("season_id", "\(seasonID)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }
}