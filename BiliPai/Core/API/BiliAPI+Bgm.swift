import Foundation

extension BiliAPI {
    /// 视频完整 BGM 列表（上游 ViewGrpcRepository.getBgmList / bgm/multiple/music）
    func bgmList(aid: Int, cid: Int) async throws -> [BgmInfo] {
        let payload: BgmListPayload = try await transport.request("/x/copyright-music-publicity/bgm/multiple/music", params: [
            ("aid", "\(aid)"), ("cid", "\(cid)")
        ])
        return payload.list ?? []
    }

    /// BGM 详情（上游 getBgmDetail，wbi 签名；参数 music_id/relation_from=bgm_page/aid/cid）
    func bgmDetail(musicId: String, aid: Int = 0, cid: Int = 0) async throws -> BgmDetailData {
        if !transport.signer.isReady { await refreshWBI() }
        var params: [(String, String)] = [("music_id", musicId), ("relation_from", "bgm_page")]
        if aid > 0 { params.append(("aid", "\(aid)")) }
        if cid > 0 { params.append(("cid", "\(cid)")) }
        return try await transport.request("/x/copyright-music-publicity/bgm/detail", params: params, wbi: true)
    }

    /// BGM 推荐视频分页（上游 getBgmRecommendVideos）
    func bgmRecommendVideos(musicId: String, aid: Int, cid: Int, page: Int = 1, pageSize: Int = 5) async throws -> [BgmRecommendVideo] {
        let payload: BgmRecommendPayload = try await transport.request("/x/copyright-music-publicity/bgm/recommend_list", params: [
            ("music_id", musicId), ("aid", "\(aid)"), ("cid", "\(cid)"), ("pn", "\(page)"), ("ps", "\(pageSize)")
        ])
        return payload.list ?? []
    }

    /// 音乐详情页完整推荐视频（上游 getAllBgmRecommendVideos：仅 music_id，过滤空 bvid 并按 bvid+cid 去重）
    func allBgmRecommendVideos(musicId: String) async throws -> [BgmRecommendVideo] {
        let payload: BgmRecommendPayload = try await transport.request("/x/copyright-music-publicity/bgm/recommend_list", params: [
            ("music_id", musicId)
        ])
        let list = (payload.list ?? []).filter { !($0.bvid ?? "").isEmpty }
        var seen = Set<String>()
        var result: [BgmRecommendVideo] = []
        for item in list {
            let key = "\(item.bvid ?? "")-\(item.cid?.value ?? 0)"
            if seen.contains(key) { continue }
            seen.insert(key)
            result.append(item)
        }
        return result
    }

    /// 音乐想听/取消想听（上游 updateBgmWish）
    func updateBgmWish(musicId: String, state: Int) async throws -> EmptyPayload {
        try await transport.postForm("/x/copyright-music-publicity/bgm/wish/update", params: [
            ("music_id", musicId), ("state", "\(state)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }
}
