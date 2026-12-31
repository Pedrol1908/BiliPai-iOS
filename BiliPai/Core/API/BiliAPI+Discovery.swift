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
        guard let result = payload.data?.modelResult, result.summary != nil || result.outline != nil else {
            throw BiliError.api(code: -404, message: "该视频暂无 AI 总结")
        }
        return result
    }
}

struct SuggestTag: Codable { let value: String?; let term: String? }
struct SuggestResult: Codable { let tag: [SuggestTag]? }
struct SuggestPayload: Codable { let result: SuggestResult? }
struct OnlineInfo: Codable { let total: FlexibleInt?; let count: FlexibleInt? }

extension BiliAPI {
    /// 搜索联想词（上游 getSearchSuggest）
    func searchSuggest(term: String) async throws -> [String] {
        guard !term.isEmpty else { return [] }
        let data = try await transport.fetchData("https://s.search.bilibili.com/main/suggest", params: [
            ("term", term), ("main_ver", "v1"), ("highlight", term)
        ])
        let payload = try transport.decode(SuggestPayload.self, from: data)
        return (payload.result?.tag ?? []).compactMap { $0.value ?? $0.term }
    }

    /// 视频当前在线观看人数（上游 getOnlineCount）
    func onlineCount(bvid: String, cid: Int) async throws -> OnlineInfo {
        try await transport.request("/x/player/online/total", params: [("bvid", bvid), ("cid", "\(cid)")])
    }

    /// 上报观看进度到 B 站历史（上游 reportHistory）
    func reportHistory(aid: Int, cid: Int, progress: Int) async throws -> EmptyPayload {
        try await transport.postForm("/x/v2/history/report", params: [
            ("aid", "\(aid)"), ("cid", "\(cid)"), ("progress", "\(progress)"),
            ("platform", "web"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 竖屏故事流（上游 StoryApi.getStoryFeed）
    func storyFeedItems(displayID: Int = 1, pageSize: Int = 20) async throws -> [StoryFeedItem] {
        let payload: StoryFeedPayload = try await transport.request("/x/v2/feed/index/story", params: [
            ("display_id", "\(displayID)"), ("fnval", "4048"), ("fnver", "0"), ("force_host", "0"),
            ("fourk", "1"), ("qn", "32"), ("ps", "\(pageSize)"), ("aid", "0"), ("bvid", "")
        ])
        return payload.items ?? []
    }

    func storyFeed(displayID: Int = 1, pageSize: Int = 20) async throws -> [FeedItem] {
        try await storyFeedItems(displayID: displayID, pageSize: pageSize).map { $0.toFeedItem() }
    }

    /// 删除单条历史（上游 deleteHistoryItem）
    func deleteHistory(kid: String) async throws -> EmptyPayload {
        try await transport.postForm("/x/v2/history/delete", params: [("kid", kid), ("csrf", vault.cookies["bili_jct"] ?? "")])
    }

    /// 搜索观看历史（上游 searchHistory）
    func searchHistory(keyword: String, page: Int = 1) async throws -> [HistoryEntry] {
        let payload: HistoryPage = try await transport.request("/x/web-interface/history/search", params: [
            ("pn", "\(page)"), ("keyword", keyword), ("business", "all")
        ])
        return payload.list ?? []
    }

    /// 清空全部历史（上游 clearHistory）
    func clearHistory() async throws -> EmptyPayload {
        try await transport.postForm("/x/v2/history/clear", params: [("csrf", vault.cookies["bili_jct"] ?? "")])
    }

    /// 点赞/取消点赞动态（上游 likeDynamic，JSON body）
    func likeDynamic(dynamicID: String, liked: Bool) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postJSON("/x/dynamic/feed/dyn/thumb", query: [("csrf", csrf), ("csrf_token", csrf)], body: [
            "dyn_id_str": dynamicID, "up": liked ? 1 : 0,
            "spmid": "333.1369.0.0", "from_spmid": "333.999.0.0"
        ])
    }

    /// 转发动态（上游 repostDynamic：Web JSON dyn_req 协议，scene=4）
    func repostDynamic(dynamicID: String, content: String) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
        let contents: [[String: Any]] = text.isEmpty ? [] : [["raw_text": text, "type": 1, "biz_id": ""]]
        let body: [String: Any] = [
            "dyn_req": [
                "content": ["contents": contents],
                "scene": 4,
                "attach_card": NSNull(),
            ],
            "web_repost_src": ["dyn_id_str": dynamicID],
        ]
        return try await transport.postJSON("/x/dynamic/feed/create/dyn", query: [
            ("csrf", csrf),
            ("platform", "web"),
            ("x-bili-device-req-json", "{\"platform\":\"web\",\"device\":\"pc\"}"),
            ("x-bili-web-req-json", "{\"spm_id\":\"333.1330\"}"),
        ], body: body)
    }

    /// 发布纯文本动态（上游 createDynamic：dynamic_svr/v1/dynamic_svr/create，multipart，type=4 纯文本）
    @discardableResult
    func createDynamic(content: String) async throws -> EmptyPayload {
        guard vault.isLoggedIn else { throw BiliError.api(code: -101, message: "请先登录后再发布动态") }
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw BiliError.api(code: -400, message: "动态内容不能为空") }
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postMultipart("https://api.vc.bilibili.com/dynamic_svr/v1/dynamic_svr/create", fields: [
            ("dynamic_id", "0"), ("type", "4"), ("rid", "0"), ("content", text), ("csrf", csrf)
        ])
    }

    /// 上传动态图片（上游 uploadCommentImage / x/dynamic/feed/draw/upload_bfs，biz=new_dyn，category=daily）
    func uploadDynamicImage(data: Data, fileName: String = "dynamic.jpg", mimeType: String = "image/jpeg") async throws -> DynamicUploadImageData {
        guard vault.isLoggedIn else { throw BiliError.api(code: -101, message: "请先登录后再上传图片") }
        let csrf = vault.cookies["bili_jct"] ?? ""
        guard !csrf.isEmpty else { throw BiliError.api(code: -101, message: "登录态缺少 CSRF") }
        let raw = try await transport.postMultipartFileRaw(
            "/x/dynamic/feed/draw/upload_bfs",
            fields: [("category", "daily"), ("biz", "new_dyn"), ("csrf", csrf)],
            fileField: "file_up", fileName: fileName, mimeType: mimeType, fileData: data
        )
        let envelope = try transport.decode(APIEnvelope<DynamicUploadImageData>.self, from: raw)
        if envelope.code != 0 { throw BiliError.api(code: envelope.code, message: envelope.message ?? "图片上传失败") }
        guard let uploaded = envelope.data, let url = uploaded.imageUrl, !url.isEmpty else {
            throw BiliError.decoding("图片上传未返回地址")
        }
        return uploaded
    }

    /// 发布带图动态（上游 DynamicCreateRepository.publish / createFeedDynamic：JSON dyn_req 协议，scene 2 图文 / 1 纯文本）
    @discardableResult
    func createDynamicWithImages(content: String, images: [DynamicUploadImageData]) async throws -> EmptyPayload {
        guard vault.isLoggedIn else { throw BiliError.api(code: -101, message: "请先登录后再发布动态") }
        let csrf = vault.cookies["bili_jct"] ?? ""
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty || !images.isEmpty else { throw BiliError.api(code: -400, message: "动态内容不能为空") }
        let contents: [[String: Any]] = text.isEmpty
            ? [["raw_text": " ", "type": 1, "biz_id": ""]]
            : [["raw_text": text, "type": 1, "biz_id": ""]]
        var dynReq: [String: Any] = [
            "content": ["contents": contents],
            "scene": images.isEmpty ? 1 : 2,
            "attach_card": NSNull(),
            "upload_id": "\(vault.profile?.mid ?? 0)_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
            "meta": ["app_meta": ["from": "create.dynamic.web", "mobi_app": "web"]]
        ]
        if !images.isEmpty {
            dynReq["pics"] = images.map { img in
                [
                    "img_src": img.imageUrl ?? "",
                    "img_width": img.imageWidth ?? 0,
                    "img_height": img.imageHeight ?? 0,
                    "img_size": img.imgSize ?? 0
                ]
            }
        }
        let body: [String: Any] = ["dyn_req": dynReq, "web_repost_src": NSNull()]
        return try await transport.postJSON("/x/dynamic/feed/create/dyn", query: [
            ("csrf", csrf),
            ("platform", "web"),
            ("x-bili-device-req-json", "{\"platform\":\"web\",\"device\":\"pc\"}"),
            ("x-bili-web-req-json", "{\"spm_id\":\"333.999\"}")
        ], body: body)
    }

    /// 编辑自己的动态（上游 editFeedDynamic / x/dynamic/feed/edit/dyn：WBI 签名 query + JSON dyn_req，当前支持修改文字）
    @discardableResult
    func editDynamic(dynamicID: String, content: String) async throws -> EmptyPayload {
        guard vault.isLoggedIn else { throw BiliError.api(code: -101, message: "请先登录后再编辑动态") }
        let csrf = vault.cookies["bili_jct"] ?? ""
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw BiliError.api(code: -400, message: "动态内容不能为空") }
        if !transport.signer.isReady { await refreshWBI() }
        let mid = vault.profile?.mid ?? 0
        let uploadID = "\(mid)_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        let metaJSON = "{\"app_meta\":{\"from\":\"create.dynamic.web\",\"mobi_app\":\"web\"}}"
        let dynReq: [String: Any] = [
            "content": ["contents": [["raw_text": text, "type": 1, "biz_id": ""]]],
            "scene": 1,
            "attach_card": NSNull(),
            "upload_id": uploadID,
            "meta": ["app_meta": ["from": "create.dynamic.web", "mobi_app": "web"]]
        ]
        let body: [String: Any] = ["dyn_req": dynReq, "dyn_id_str": dynamicID]
        return try await transport.postJSON("/x/dynamic/feed/edit/dyn", query: [
            ("platform", "web"), ("csrf", csrf),
            ("x-bili-device-req-json", "{\"platform\":\"web\",\"device\":\"pc\",\"spmid\":\"333.1368\"}"),
            ("w_dyn_req.upload_id", uploadID), ("w_dyn_req.meta", metaJSON)
        ], body: body, wbi: true)
    }

    /// 删除自己的动态（上游 DynamicDeletePolicy / x/dynamic/feed/operate/remove）
    func deleteDynamic(dynamicID: String, dynType: Int? = nil, ridStr: String? = nil) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        var body: [String: Any] = ["dyn_id_str": dynamicID]
        if let dynType, dynType > 0 { body["dyn_type"] = dynType }
        if let ridStr, !ridStr.isEmpty { body["rid_str"] = ridStr }
        return try await transport.postJSON("/x/dynamic/feed/operate/remove", query: [
            ("csrf", csrf), ("platform", "web")
        ], body: body)
    }

    /// 置顶 / 取消置顶自己的动态（上游 setDynamicTop / removeDynamicTop，JSON body {"dyn_str": id}）
    func setDynamicTop(dynamicID: String, top: Bool) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        let path = top ? "/x/dynamic/feed/space/set_top" : "/x/dynamic/feed/space/rm_top"
        return try await transport.postJSON(path, query: [("csrf", csrf)], body: ["dyn_str": dynamicID])
    }

    /// 设置动态可见范围（上游 setDynamicVisibility：object_id 为 JSON 字符串，action=private_pub 仅自己 / public_pub 公开）
    func setDynamicVisibility(dynamicID: String, dynType: Int, isPrivate: Bool) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        let objectID = "{\"dyn_id\":\"\(dynamicID)\",\"dyn_type\":\(dynType)}"
        return try await transport.postJSON("/x/dynamic/feed/dyn/private_pub_setting", query: [
            ("csrf", csrf), ("platform", "web")
        ], body: ["object_id": objectID, "action": isPrivate ? "private_pub" : "public_pub"])
    }
}