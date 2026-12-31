import Foundation

extension BiliAPI {
    /// 私信分享最近联系人（适配上游 MessageShareGrpcRepository.getShareTargets / ImInterface/ShareList）
    func messageShareTargets(size: Int = 5) async throws -> [MessageShareTarget] {
        let request = ProtobufWriter.message { w in
            w.int32(1, min(max(size, 1), 30))
        }
        let payload = try await grpc.request(
            path: "/bilibili.im.interface.v1.ImInterface/ShareList",
            message: request
        )
        return Self.parseMessageShareTargets(payload)
    }

    static func parseMessageShareTargets(_ data: Data) -> [MessageShareTarget] {
        var seen = Set<Int64>()
        var result: [MessageShareTarget] = []
        for field in ProtobufMessage.fields(data) where field.number == 1 && field.wire == 2 {
            let fields = ProtobufMessage.fields(field.bytes)
            let mid = fields.pbNumber(1)
            guard mid > 0, !seen.contains(mid) else { continue }
            seen.insert(mid)
            result.append(MessageShareTarget(mid: mid, name: fields.pbText(2), avatarUrl: fields.pbText(3)))
        }
        return result
    }

    /// 发送动态分享卡片（适配上游 buildDynamicShareSendRequest / ImInterface/SendMsg）
    func sendDynamicShare(receiverID: Int64, content: String, messageType: Int = 7) async throws -> Int64 {
        guard receiverID > 0 else { throw BiliGrpcError.decoding("无效的接收者") }
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw BiliGrpcError.decoding("分享内容为空") }
        let senderUid = vault.profile?.mid ?? Int(vault.cookies["DedeUserID"] ?? "") ?? 0
        guard senderUid > 0 else { throw BiliGrpcError.decoding("无法获取用户信息，请重新登录") }
        let message = ProtobufWriter.message { w in
            w.int64(1, Int64(senderUid))
            w.int32(2, 1)
            w.int64(3, receiverID)
            w.int32(5, messageType)
            w.string(6, content)
            w.int64(8, Int64(Date().timeIntervalSince1970))
            w.int32(16, 1)
        }
        let payload = ProtobufWriter.message { w in
            w.bytes(1, message)
            w.string(5, UUID().uuidString)
        }
        let response = try await grpc.request(
            path: "/bilibili.im.interface.v1.ImInterface/SendMsg",
            message: payload
        )
        return ProtobufMessage.fields(response).pbNumber(1)
    }

    /// 直播间分享卡片内容（上游 buildLiveSharePayload：messageType=14，卡片含 cover/sourceID/title/url/authorID/source/desc/author）
    static func liveShareCardContent(roomID: Int, title: String, coverURL: String?, author: String?, authorID: Int) -> String {
        let url = "https://live.bilibili.com/\(roomID)"
        let cleanTitle = title.isEmpty ? "直播间" : title
        let card: [String: Any] = [
            "cover": coverURL ?? "",
            "sourceID": "\(roomID)",
            "title": cleanTitle,
            "url": url,
            "authorID": "\(authorID)",
            "source": "直播",
            "desc": cleanTitle,
            "author": author ?? ""
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: card, options: []),
              let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }

    /// 视频分享卡片内容（对齐上游 ContentSharePayload：source=5，id=aid/bvid，headline=title，含 url/thumb/author/author_id）
    static func videoShareCardContent(bvid: String, title: String, coverURL: String?, author: String?, aid: Int? = nil, authorID: Int? = nil) -> String {
        let cleanTitle = title.isEmpty ? "B站视频" : title
        var card: [String: Any] = [
            "id": (aid ?? 0) > 0 ? "\(aid ?? 0)" : bvid,
            "title": cleanTitle,
            "headline": cleanTitle,
            "source": 5,
            "url": "https://www.bilibili.com/video/\(bvid)",
            "author": author ?? "",
            "author_id": "\(authorID ?? 0)"
        ]
        if let coverURL, !coverURL.isEmpty { card["thumb"] = coverURL }
        guard let data = try? JSONSerialization.data(withJSONObject: card, options: []),
              let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }

    /// 动态分享卡片内容（适配上游 buildDynamicShareCardContent）
    @MainActor
    static func dynamicShareCardContent(for entry: DynamicEntry) -> String {
        let parsed = DynamicModel.parseCard(entry.card)
        let body = String(parsed.text.prefix(120))
        let isDynamic = entry.basic?.commentType?.value == 17
        let idString = entry.dynamicId.map { String($0.value) } ?? entry.desc?.dynamicId.map { String($0.value) } ?? ""
        let sourceId: String
        if isDynamic {
            sourceId = idString
        } else {
            let rid = entry.basic?.ridStr ?? ""
            sourceId = rid.isEmpty ? idString : rid
        }
        let thumb = isDynamic ? (entry.displayUser?.face ?? "") : (parsed.images.first ?? "")
        let author = entry.displayUser?.uname ?? ""
        let authorId = entry.displayUser?.uid?.value ?? 0
        let title = body.isEmpty ? "动态" : body
        var card: [String: Any] = [
            "id": sourceId,
            "title": title,
            "headline": "",
            "source": isDynamic ? 11 : 2,
            "author": author,
        ]
        if !thumb.isEmpty { card["thumb"] = thumb }
        if authorId > 0 { card["author_id"] = String(authorId) }
        guard let data = try? JSONSerialization.data(withJSONObject: card, options: []),
              let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }
}
