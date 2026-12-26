import Foundation

private struct RegionListPayload<T: Codable>: Codable { let list: [T]? }

extension BiliAPI {
    // MARK: - 分区频道
    func regionVideos(rid: Int, page: Int = 1) async throws -> [FeedItem] {
        let payload: RegionPayload = try await transport.request("/x/web-interface/dynamic/region", params: [
            ("rid", "\(rid)"), ("pn", "\(page)"), ("ps", "20")
        ])
        return payload.archives ?? []
    }

    func ranking(rid: Int) async throws -> [FeedItem] {
        let payload: RegionListPayload<FeedItem> = try await transport.request("/x/web-interface/ranking/v2", params: [
            ("rid", "\(rid)"), ("type", "all")
        ])
        return payload.list ?? []
    }

    // MARK: - 关注动态流
    func followingFeed(page: Int = 1) async throws -> [FeedItem] {
        let payload: FollowFeedPayload = try await transport.requestAbsolute(
            "https://api.bilibili.com/x/web-interface/feed/follow",
            params: [("page", "\(page)"), ("page_size", "20")]
        )
        return (payload.list ?? []).map { $0.toFeedItem() }
    }

    // MARK: - AI 视频总结
    func videoSummary(bvid: String, cid: Int, upMid: Int) async throws -> AISummaryModelResult {
        if !transport.signer.isReady { await refreshWBI() }
        let payload: AISummaryPayload = try await transport.request("/x/web-interface/view/conclusion/get", params: [
            ("bvid", bvid), ("cid", "\(cid)"), ("up_mid", "\(upMid)")
        ], wbi: true)
        guard let result = payload.data?.model_result, result.summary != nil || result.outline != nil else {
            throw BiliError.api(code: -404, message: "该视频暂无 AI 总结")
        }
        return result
    }
}