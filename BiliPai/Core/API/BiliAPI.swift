import Foundation

private struct ListPayload<T: Codable>: Codable { let list: [T]? }

/// 语义化业务接口层
final class BiliAPI: ObservableObject {
    let transport: BiliTransport
    let vault: CredentialVault
    let grpc: BiliGrpcClient

    init(vault: CredentialVault) {
        self.vault = vault
        self.transport = BiliTransport(vault: vault)
        self.grpc = BiliGrpcClient(vault: vault)
    }

    func bootstrap() async {
        await refreshWBI()
        await ensureFingerprint()
        if vault.isLoggedIn { await refreshProfile() }
    }

    func refreshWBI() async {
        do {
            let data = try await transport.fetchData("/x/web-interface/nav")
            let envelope = try transport.decode(APIEnvelope<NavInfo>.self, from: data)
            if let keys = envelope.data?.wbiImg {
                transport.signer.update(imgURL: keys.imgUrl, subURL: keys.subUrl)
            }
            if envelope.code == 0, let info = envelope.data, let mid = info.mid?.value {
                vault.saveProfile(AccountProfile(
                    mid: mid,
                    name: info.uname ?? "哔哩用户",
                    avatar: info.face,
                    vipType: info.vipType?.value
                ))
            }
        } catch {
            // 启动阶段失败不阻断页面，后续请求会重试
        }
    }

    func refreshProfile() async {
        do {
            let info: NavInfo = try await transport.request("/x/web-interface/nav", acceptsNotLoggedIn: true)
            if let mid = info.mid?.value {
                vault.saveProfile(AccountProfile(
                    mid: mid,
                    name: info.uname ?? "哔哩用户",
                    avatar: info.face,
                    vipType: info.vipType?.value
                ))
            }
        } catch { }
    }

    func ensureFingerprint() async {
        guard vault.cookies["buvid3"] == nil else { return }
        do {
            let fp: FingerprintInfo = try await transport.request("/x/frontend/finger/spi")
            if let b3 = fp.b3 { vault.setCookie("buvid3", b3) }
            if let b4 = fp.b4 { vault.setCookie("buvid4", b4) }
        } catch { }
    }

    // MARK: - 首页
    func recommend(index: Int = 1) async throws -> [FeedItem] {
        let payload: RcmdPayload = try await transport.request("/x/web-interface/index/top/feed/rcmd", params: [
            ("ps", "12"), ("fresh_type", "3"), ("feed_version", "V8"),
            ("fresh_idx", "\(index)"), ("fresh_idx_1h", "\(index)")
        ])
        return payload.item ?? []
    }

    func popular(page: Int) async throws -> [FeedItem] {
        let payload: ListPayload<FeedItem> = try await transport.request("/x/web-interface/popular", params: [
            ("ps", "20"), ("pn", "\(page)")
        ])
        return payload.list ?? []
    }

    func ranking() async throws -> [FeedItem] {
        let payload: ListPayload<FeedItem> = try await transport.request("/x/web-interface/ranking/v2", params: [
            ("rid", "0"), ("type", "all")
        ])
        return payload.list ?? []
    }

    // MARK: - 详情与取流
    func detail(bvid: String) async throws -> VideoDetail {
        try await transport.request("/x/web-interface/view", params: [("bvid", bvid)])
    }

    func playback(bvid: String, cid: Int, quality: Int) async throws -> PlaybackSource {
        try await transport.request("/x/player/playurl", params: [
            ("bvid", bvid),
            ("cid", "\(cid)"),
            ("qn", "\(quality)"),
            ("fnval", "4048"),
            ("fnver", "0"),
            ("fourk", "1"),
        ])
    }

    func danmakuSegment(cid: Int, aid: Int, index: Int) async throws -> ([DanmakuItem], Int) {
        let data = try await transport.fetchData("/x/v2/dm/web/seg.so", params: [
            ("type", "1"), ("oid", "\(cid)"), ("pid", "\(aid)"), ("segment_index", "\(index)")
        ])
        return DanmakuSegmentDecoder.decode(data)
    }

    func danmakuAll(cid: Int, aid: Int) async -> [DanmakuItem] {
        guard let first = try? await danmakuSegment(cid: cid, aid: aid, index: 1) else { return [] }
        var all = first.0
        let pages = min(first.1, 12)
        if pages > 1 {
            for idx in 2...pages {
                if let chunk = try? await danmakuSegment(cid: cid, aid: aid, index: idx) {
                    all.append(contentsOf: chunk.0)
                }
            }
        }
        return all.sorted { $0.progress < $1.progress }
    }

    // MARK: - 发现
    func search(
        keyword: String,
        page: Int = 1,
        order: String = "totalrank",
        duration: Int = 0,
        tids: Int = 0,
        pubBegin: Int? = nil,
        pubEnd: Int? = nil
    ) async throws -> [FeedItem] {
        if !transport.signer.isReady { await refreshWBI() }
        var params: [(String, String)] = [
            ("search_type", "video"),
            ("keyword", keyword),
            ("page", "\(page)"),
        ]
        if order != "totalrank" { params.append(("order", order)) }
        params.append(("duration", "\(duration)"))
        if tids != 0 { params.append(("tids", "\(tids)")) }
        if let pubBegin { params.append(("pubtime_begin_s", "\(pubBegin)")) }
        if let pubEnd { params.append(("pubtime_end_s", "\(pubEnd)")) }
        params.append(contentsOf: [("page_size", "20"), ("platform", "pc"), ("web_location", "1430654")])
        let payload: SearchPayload = try await transport.request("/x/web-interface/wbi/search/type", params: params, wbi: true)
        return payload.result ?? []
    }

    func bangumi(page: Int = 1) async throws -> [BangumiItem] {
        let payload: BangumiPayload = try await transport.request("/pgc/season/index/result", params: [
            ("season_type", "1"), ("page", "\(page)"), ("pagesize", "20")
        ])
        return payload.list ?? []
    }

    func dynamics(hostUID: Int? = nil) async throws -> [DynamicEntry] {
        var params: [(String, String)] = [("offset_dynamic_id", "0")]
        if let hostUID { params.append(("host_uid", "\(hostUID)")) }
        let url = "https://api.vc.bilibili.com/dynamic_svr/v1/dynamic_svr/space_history"
        let data = try await transport.fetchData(url, params: params)
        let envelope = try transport.decode(DynamicEnvelope.self, from: data)
        return envelope.cards ?? []
    }

    // MARK: - 我的
    func history() async throws -> [HistoryEntry] {
        let payload: HistoryPage = try await transport.request("/x/web-interface/history/cursor", params: [
            ("max", "0"), ("view_at", "0"), ("ps", "30")
        ])
        return payload.list ?? []
    }

    func favorites(uid: Int) async throws -> [FavoriteFolder] {
        let payload: FavoritePayload = try await transport.request("/x/v3/fav/folder/created/list-all", params: [
            ("up_mid", "\(uid)")
        ])
        return payload.list ?? []
    }

    // MARK: - 扫码登录
    func qrGenerate() async throws -> QRGenerateResult {
        try await transport.request("/x/passport-login/web/qrcode/generate")
    }

    func qrPoll(key: String) async throws -> QRPollResult {
        let result: QRPollResult = try await transport.request("/x/passport-login/web/qrcode/poll", params: [
            ("qrcode_key", key)
        ])
        if result.code?.value == 0, let urlString = result.url, let url = URL(string: urlString) {
            vault.absorbCookies(from: url)
            await refreshProfile()
        }
        return result
    }
}

private struct DynamicEnvelope: Codable {
    let cards: [DynamicEntry]?
}

private struct RcmdPayload: Codable {
    let item: [FeedItem]?
}