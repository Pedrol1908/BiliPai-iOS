import Foundation

private struct SpaceMediaList: Codable { let vlist: [SpaceMediaItem]? }
private struct SpaceArcList: Codable { let list: SpaceMediaList? }
private struct SpaceMediaItem: Codable { let bvid: String?; let title: String?; let pic: String?; let play: FlexibleInt?; let created: FlexibleInt?; let author: String? }
private struct SearchUserPayload: Codable { let result: [SearchUser]? }
private struct SearchMediaPayload: Codable { let result: [SearchMediaBangumi]? }

extension BiliAPI {
    // MARK: - 评论
    /// type=1 视频，type=17 动态（适配上游 DynamicCommentPreviewApi 的 Web 等效）
    func comments(aid: Int, sort: Int = 2, page: Int = 1, type: Int = 1) async throws -> CommentPayload {
        try await transport.request("/x/v2/reply", params: [
            ("type", "\(type)"), ("oid", "\(aid)"), ("sort", "\(sort)"), ("pn", "\(page)"), ("ps", "20")
        ])
    }

    func subComments(aid: Int, root: Int, page: Int = 1, type: Int = 1) async throws -> CommentPayload {
        try await transport.request("/x/v2/reply/reply", params: [
            ("type", "\(type)"), ("oid", "\(aid)"), ("root", "\(root)"), ("pn", "\(page)"), ("ps", "10")
        ])
    }

    /// 举报评论（上游 reportReply / x/v2/reply/report）
    @discardableResult
    func reportComment(aid: Int, rpid: Int, reason: Int, content: String = "", type: Int = 1) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("/x/v2/reply/report", params: [
            ("oid", "\(aid)"), ("type", "\(type)"), ("rpid", "\(rpid)"),
            ("reason", "\(reason)"), ("content", content), ("csrf", csrf)
        ])
    }

    func likeComment(aid: Int, rpid: Int, liked: Bool, type: Int = 1) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("/x/v2/reply/action", params: [
            ("csrf", csrf), ("oid", "\(aid)"), ("rpid", "\(rpid)"), ("type", "\(type)"), ("action", liked ? "1" : "0")
        ])
    }

    /// 删除自己的评论（上游 deleteReply / x/v2/reply/del）
    @discardableResult
    func deleteComment(aid: Int, rpid: Int, type: Int = 1) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("/x/v2/reply/del", params: [
            ("oid", "\(aid)"), ("type", "\(type)"), ("rpid", "\(rpid)"), ("csrf", csrf)
        ])
    }

    func addComment(aid: Int, text: String, root: Int? = nil, reply: Int? = nil, type: Int = 1, pictures: String? = nil, syncToDynamic: Bool = false) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        var params = [("csrf", csrf), ("oid", "\(aid)"), ("type", "\(type)"), ("plat", "1"), ("message", text)]
        if let root { params.append(("root", "\(root)")) }
        if let reply { params.append(("parent", "\(reply)")) }
        if let pictures, !pictures.isEmpty { params.append(("pictures", pictures)) }
        if syncToDynamic { params.append(("sync_to_dynamic", "1")) }
        return try await transport.postForm("/x/v2/reply/add", params: params)
    }

    // MARK: - 直播
    /// 直播分区列表（上游 getLiveAreaList：room/v1/Area/getList 返回父分区与子分区）
    func liveAreaList() async throws -> [LiveAreaParent] {
        try await transport.requestAbsolute("https://api.live.bilibili.com/room/v1/Area/getList")
    }

    /// 分区直播列表（上游 getLiveSecondAreaList：支持子分区 area_id 与 sort_type=online/live_time）
    func liveRooms(parentArea: Int = 0, areaID: Int = 0, page: Int = 1, sortType: String = "online") async throws -> [LiveRoom] {
        var params: [(String, String)] = [
            ("platform", "web"),
            ("parent_area_id", "\(parentArea)"),
            ("page", "\(page)"),
            ("sort_type", sortType),
        ]
        if areaID > 0 { params.append(("area_id", "\(areaID)")) }
        let payload: LiveListPayload = try await transport.requestAbsolute(
            "https://api.live.bilibili.com/xlive/web-interface/v1/second/getList",
            params: params
        )
        return payload.list ?? []
    }

    /// 关注的直播（上游 getFollowedLive：xlive/web-ucenter/user/following）
    func followedLive(page: Int = 1, pageSize: Int = 20) async throws -> [LiveRoom] {
        let payload: FollowedLivePayload = try await transport.requestAbsolute(
            "https://api.live.bilibili.com/xlive/web-ucenter/user/following",
            params: [
                ("page", "\(page)"), ("page_size", "\(pageSize)"),
                ("ignoreRecord", "1"), ("hit_ab", "true")
            ]
        )
        return (payload.list ?? []).map { $0.toLiveRoom() }
    }

    /// 直播间高能榜（上游 getLiveContributionRank：wbi 签名 + queryContributionRank）
    func liveContributionRank(roomID: Int, ruid: Int, type: String, switchValue: String, page: Int = 1) async throws -> [LiveContributionRankItem] {
        if !transport.signer.isReady { await refreshWBI() }
        let payload: LiveContributionRankPayload = try await transport.requestAbsolute(
            "https://api.live.bilibili.com/xlive/general-interface/v1/rank/queryContributionRank",
            params: [
                ("ruid", "\(ruid)"), ("room_id", "\(roomID)"), ("page", "\(page)"),
                ("page_size", "100"), ("type", type), ("switch", switchValue),
                ("platform", "web"), ("web_location", "444.8")
            ],
            wbi: true
        )
        return payload.item ?? []
    }

    /// 直播间点赞（上游 clickLike / likeReportV3：wbi 签名表单，字段 click_time/room_id/uid/anchor_id/web_location/csrf）
    func likeLiveRoom(roomID: Int, anchorID: Int, clickTime: Int = Int(Date().timeIntervalSince1970)) async throws -> EmptyPayload {
        if !transport.signer.isReady { await refreshWBI() }
        let csrf = vault.cookies["bili_jct"] ?? ""
        guard let uid = vault.profile?.mid ?? Int(vault.cookies["DedeUserID"] ?? ""), csrf.isEmpty == false else {
            throw BiliError.api(code: -101, message: "请先登录")
        }
        var params: [(String, String)] = [
            ("click_time", "\(clickTime)"), ("room_id", "\(roomID)"), ("uid", "\(uid)"),
            ("web_location", "444.8"), ("csrf", csrf)
        ]
        if anchorID > 0 { params.append(("anchor_id", "\(anchorID)")) }
        return try await transport.postForm(
            "https://api.live.bilibili.com/xlive/app-ucenter/v1/like_info_v3/like/likeReportV3",
            params: params, wbi: true
        )
    }

    /// 进房上报（上游 reportRoomEntry / roomEntryAction：写入直播观看历史）
    func reportLiveRoomEntry(roomID: Int) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm(
            "https://api.live.bilibili.com/xlive/web-room/v1/index/roomEntryAction",
            params: [("room_id", "\(roomID)"), ("platform", "pc"), ("csrf", csrf), ("csrf_token", csrf)]
        )
    }

    func liveRoomDetail(roomID: Int) async throws -> LiveRoomDetail {
        let payload: LiveRoomDetailPayload = try await transport.requestAbsolute(
            "https://api.live.bilibili.com/xlive/web-room/v1/index/getInfoByRoom",
            params: [("room_id", "\(roomID)")]
        )
        guard let detail = payload.data else { throw BiliError.decoding("直播间信息为空") }
        return detail
    }

    func livePlayURL(roomID: Int, quality: Int = 80) async throws -> String? {
        let payload: LivePlayURLPayload = try await transport.requestAbsolute(
            "https://api.live.bilibili.com/xlive/web-room/v2/index/getRoomPlayInfo",
            params: [
                ("room_id", "\(roomID)"), ("protocol", "0,1"), ("format", "0,1,2"),
                ("codec", "0,1"), ("qn", "\(quality)"), ("platform", "web"),
            ]
        )
        for stream in payload.playurlInfo?.playurl?.stream ?? [] {
            guard stream.protocolName == "http_stream" else { continue }
            for format in stream.format ?? [] where format.formatName == "flv" || format.formatName == "ts" {
                for codec in format.codec ?? [] {
                    if let base = codec.baseUrl, let info = codec.urlInfo?.first,
                       let host = info.host, let extra = info.extra {
                        return host + base + extra
                    }
                }
            }
        }
        return nil
    }

    // MARK: - 私信
    func imSessions() async throws -> [IMSession] {
        let payload: IMSessionPayload = try await transport.requestAbsolute(
            "https://api.vc.bilibili.com/session_svr/v1/session_svr/get_sessions",
            params: [("recent_count", "20"), ("session_type", "1")]
        )
        return payload.sessionList ?? []
    }

    func imMessages(talkerID: Int, size: Int = 20) async throws -> [IMMessage] {
        let payload: IMMessagePayload = try await transport.requestAbsolute(
            "https://api.vc.bilibili.com/svr_sync/v1/svr_sync/fetch_session_msgs",
            params: [("talker_id", "\(talkerID)"), ("session_type", "1"), ("size", "\(size)")]
        )
        return payload.messages ?? []
    }

    func imSend(talkerID: Int, text: String) async throws -> EmptyPayload {
        let contentJSON = "{\"content\":\(Self.quoteJSON(text))}"
        let sender = vault.profile?.mid ?? 0
        let now = Int(Date().timeIntervalSince1970)
        return try await transport.postForm("https://api.vc.bilibili.com/web_im/v1/web_im/send_msg", params: [
            ("msg[sender_uid]", "\(sender)"),
            ("msg[receiver_id]", "\(talkerID)"),
            ("msg[receiver_type]", "1"),
            ("msg[msg_type]", "1"),
            ("msg[content]", contentJSON),
            ("msg[dev_id]", UUID().uuidString),
            ("msg[timestamp]", "\(now)"),
            ("csrf", vault.cookies["bili_jct"] ?? ""),
        ])
    }

    /// 上传私信图片（上游 uploadPrivateImage：upload_bfs，biz=im）
    func imUploadImage(data: Data, fileName: String = "message_image.jpg", mimeType: String = "image/jpeg") async throws -> DynamicUploadImageData {
        guard vault.isLoggedIn else { throw BiliError.api(code: -101, message: "请先登录后再发送图片") }
        let csrf = vault.cookies["bili_jct"] ?? ""
        guard !csrf.isEmpty else { throw BiliError.api(code: -101, message: "登录态缺少 CSRF") }
        let raw = try await transport.postMultipartFileRaw(
            "/x/dynamic/feed/draw/upload_bfs",
            fields: [("biz", "im"), ("csrf", csrf)],
            fileField: "file_up", fileName: fileName, mimeType: mimeType, fileData: data
        )
        let envelope = try transport.decode(APIEnvelope<DynamicUploadImageData>.self, from: raw)
        if envelope.code != 0 { throw BiliError.api(code: envelope.code, message: envelope.message ?? "图片上传失败") }
        guard let uploaded = envelope.data, let url = uploaded.imageUrl, !url.isEmpty else {
            throw BiliError.decoding("图片上传未返回地址")
        }
        return uploaded
    }

    /// 移除私信会话（上游 removeSession / session_svr/v1/session_svr/remove_session）
    @discardableResult
    func imRemoveSession(talkerID: Int) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("https://api.vc.bilibili.com/session_svr/v1/session_svr/remove_session", params: [
            ("talker_id", "\(talkerID)"), ("session_type", "1"),
            ("csrf", csrf), ("csrf_token", csrf)
        ])
    }

    /// 置顶/取消置顶私信会话（上游 setTop / session_svr/v1/session_svr/set_top，op_type 0=置顶 1=取消）
    @discardableResult
    func imSetTop(talkerID: Int, opType: Int) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("https://api.vc.bilibili.com/session_svr/v1/session_svr/set_top", params: [
            ("talker_id", "\(talkerID)"), ("session_type", "1"), ("op_type", "\(opType)"),
            ("csrf", csrf), ("csrf_token", csrf)
        ])
    }

    /// 撤回私信消息（上游 withdrawMessage：send_msg msg_type=5，content 为 msg_key 字符串）
    @discardableResult
    func imWithdrawMessage(talkerID: Int, msgKey: Int) async throws -> EmptyPayload {
        let sender = vault.profile?.mid ?? 0
        let now = Int(Date().timeIntervalSince1970)
        return try await transport.postForm("https://api.vc.bilibili.com/web_im/v1/web_im/send_msg", params: [
            ("msg[sender_uid]", "\(sender)"),
            ("msg[receiver_id]", "\(talkerID)"),
            ("msg[receiver_type]", "1"),
            ("msg[msg_type]", "5"),
            ("msg[content]", "\(msgKey)"),
            ("msg[dev_id]", UUID().uuidString),
            ("msg[timestamp]", "\(now)"),
            ("csrf", vault.cookies["bili_jct"] ?? ""),
        ])
    }

    /// 标记私信会话已读（上游 updateAck / session_svr/v1/session_svr/update_ack）
    @discardableResult
    func imMarkRead(talkerID: Int, ackSeqno: Int) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("https://api.vc.bilibili.com/session_svr/v1/session_svr/update_ack", params: [
            ("talker_id", "\(talkerID)"), ("session_type", "1"), ("ack_seqno", "\(ackSeqno)"),
            ("csrf", csrf), ("csrf_token", csrf)
        ])
    }

    /// 发送私信图片消息（上游 sendImageMessage：msg_type=2，content={url,height,width,imageType,original,size}）
    func imSendImage(talkerID: Int, image: DynamicUploadImageData, imageType: String = "jpeg") async throws -> EmptyPayload {
        let payload: [String: Any] = [
            "url": image.imageUrl ?? "",
            "height": image.imageHeight ?? 0,
            "width": image.imageWidth ?? 0,
            "imageType": imageType,
            "original": 1,
            "size": image.imgSize ?? 0
        ]
        let contentJSON = (try? JSONSerialization.data(withJSONObject: payload)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
        let sender = vault.profile?.mid ?? 0
        let now = Int(Date().timeIntervalSince1970)
        return try await transport.postForm("https://api.vc.bilibili.com/web_im/v1/web_im/send_msg", params: [
            ("msg[sender_uid]", "\(sender)"),
            ("msg[receiver_id]", "\(talkerID)"),
            ("msg[receiver_type]", "1"),
            ("msg[msg_type]", "2"),
            ("msg[content]", contentJSON),
            ("msg[dev_id]", UUID().uuidString),
            ("msg[timestamp]", "\(now)"),
            ("csrf", vault.cookies["bili_jct"] ?? ""),
        ])
    }

    private static func quoteJSON(_ text: String) -> String {
        let data = try? JSONEncoder().encode(text)
        return data.flatMap { String(data: $0, encoding: .utf8) } ?? "\"\""
    }

    // MARK: - 稍后再看
    func watchLaterList() async throws -> [FeedItem] {
        let payload: WatchLaterPayload = try await transport.request("/x/v2/watchlater")
        return payload.list ?? []
    }

    func watchLaterAdd(bvid: String) async throws -> EmptyPayload {
        try await transport.postForm("/x/v2/watchlater/add", params: [
            ("bvid", bvid), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    func watchLaterRemove(bvid: String) async throws -> EmptyPayload {
        try await transport.postForm("/x/v2/watchlater/del", params: [
            ("bvid", bvid), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 清空稍后再看（上游 clearWatchLater / x/v2/history/toview/clear）
    @discardableResult
    func watchLaterClear() async throws -> EmptyPayload {
        try await transport.postForm("/x/v2/history/toview/clear", params: [
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    // MARK: - 空间 / 用户
    func spaceCard(mid: Int) async throws -> SpaceCardPayload {
        try await transport.request("/x/web-interface/card", params: [("mid", "\(mid)")])
    }

    func spaceVideos(mid: Int, page: Int = 1, order: String = "pubdate", keyword: String = "") async throws -> [FeedItem] {
        if !transport.signer.isReady { await refreshWBI() }
        var params: [(String, String)] = [
            ("mid", "\(mid)"), ("pn", "\(page)"), ("ps", "20"), ("order", order)
        ]
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { params.append(("keyword", trimmed)) }
        let raw: SpaceArcList = try await transport.request("/x/space/wbi/arc/search", params: params, wbi: true)
        return (raw.list?.vlist ?? []).map { item in
            FeedItem(bvid: item.bvid, aid: nil, cid: nil, title: item.title, pic: item.pic,
                     desc: nil, duration: nil, pubdate: item.created,
                     owner: Owner(mid: FlexibleInt(mid), name: item.author, face: nil), stat: nil)
        }
    }

    // MARK: - 搜索扩展
    func searchUsers(
        keyword: String,
        page: Int = 1,
        order: String = "0",
        orderSort: Int = 0,
        userType: Int = 0
    ) async throws -> [SearchUser] {
        if !transport.signer.isReady { await refreshWBI() }
        var params: [(String, String)] = [
            ("search_type", "bili_user"),
            ("keyword", keyword),
            ("page", "\(page)"),
        ]
        if order != "0" { params.append(("order", order)) }
        params.append(("order_sort", "\(orderSort)"))
        params.append(("user_type", "\(userType)"))
        params.append(contentsOf: [("page_size", "20"), ("platform", "pc"), ("web_location", "1430654")])
        let payload: SearchUserPayload = try await transport.request("/x/web-interface/wbi/search/type", params: params, wbi: true)
        return payload.result ?? []
    }

    func searchBangumi(keyword: String, page: Int = 1) async throws -> [SearchMediaBangumi] {
        if !transport.signer.isReady { await refreshWBI() }
        let payload: SearchMediaPayload = try await transport.request("/x/web-interface/wbi/search/type", params: [
            ("search_type", "media_bangumi"), ("keyword", keyword), ("page", "\(page)")
        ], wbi: true)
        return payload.result ?? []
    }

    /// 直播搜索（上游 searchLive / buildSearchLiveWebParams）
    func searchLiveRooms(keyword: String, page: Int = 1, order: String = "online") async throws -> (rooms: [LiveSearchRoom], hasMore: Bool) {
        if !transport.signer.isReady { await refreshWBI() }
        var params: [(String, String)] = [
            ("search_type", "live_room"),
            ("keyword", keyword),
            ("page", "\(page)"),
        ]
        if order != "online" { params.append(("order", order)) }
        params.append(contentsOf: [("page_size", "20"), ("platform", "pc"), ("web_location", "1430654")])
        let payload: LiveSearchPayload = try await transport.request("/x/web-interface/wbi/search/type", params: params, wbi: true)
        let rooms = payload.result ?? []
        let numPages = payload.numPages?.value ?? 0
        let hasMore = numPages > 0 ? page < numPages : rooms.count >= 20
        return (rooms, hasMore)
    }

    // MARK: - 字幕
    func playerV2(bvid: String, cid: Int) async throws -> PlayerV2Data {
        try await transport.request("/x/player/v2", params: [
            ("bvid", bvid), ("cid", "\(cid)")
        ])
    }

    func subtitleTracks(bvid: String, cid: Int) async throws -> [SubtitleTrack] {
        try await playerV2(bvid: bvid, cid: cid).subtitle?.subtitles ?? []
    }

    func fetchSubtitle(urlString: String) async throws -> [SubtitleEntry] {
        let absolute = urlString.hasPrefix("//") ? "https:" + urlString : urlString
        let data = try await transport.fetchData(absolute)
        let doc = try transport.decode(SubtitleDocument.self, from: data)
        return doc.body ?? []
    }
}
