import Foundation

extension BiliAPI {
    /// 动态点赞/转发互动列表（适配上游 gRPC DynamicReactionApi / Dynamic/ReactionList）
    func dynamicReactions(entry: DynamicEntry, offset: String = "") async throws -> DynamicReactionPage {
        let idString = entry.dynamicId.map { String($0.value) } ?? entry.desc?.dynamicId.map { String($0.value) } ?? ""
        guard let dynID = Int64(idString), dynID > 0 else {
            throw BiliGrpcError.decoding("该动态缺少 ID，无法加载互动")
        }
        guard let typeValue = Self.dynamicReactionType(entry.type) else {
            throw BiliGrpcError.decoding("暂不支持此动态类型：\(entry.type ?? "") ")
        }
        let rid = Int64(entry.basic?.ridStr ?? "") ?? 0
        let request = ProtobufWriter.message { w in
            w.int64(1, dynID)
            w.int64(2, typeValue)
            w.int64(3, rid)
            w.string(4, offset)
        }
        let payload = try await grpc.request(
            path: "/bilibili.app.dynamic.v2.Dynamic/ReactionList",
            message: request
        )
        return Self.parseDynamicReactionReply(payload)
    }

    /// 上游 Extend.dyn_type 位值（与 DynamicType 展示枚举不同）
    static func dynamicReactionType(_ raw: String?) -> Int64? {
        if let raw, let numeric = Int64(raw), numeric > 0 { return numeric }
        switch raw ?? "" {
        case "DYNAMIC_TYPE_FORWARD": return 1
        case "DYNAMIC_TYPE_DRAW": return 2
        case "DYNAMIC_TYPE_WORD": return 4
        case "DYNAMIC_TYPE_AV": return 8
        case "DYNAMIC_TYPE_ARTICLE": return 64
        case "DYNAMIC_TYPE_MUSIC": return 256
        case "DYNAMIC_TYPE_PGC": return 512
        case "DYNAMIC_TYPE_COMMON_SQUARE": return 2048
        case "DYNAMIC_TYPE_COMMON_VERTICAL": return 2049
        case "DYNAMIC_TYPE_LIVE": return 4200
        case "DYNAMIC_TYPE_LIVE_RCMD": return 4308
        default: return nil
        }
    }

    private static func parseDynamicReactionReply(_ data: Data) -> DynamicReactionPage {
        let fields = ProtobufMessage.fields(data)
        let users: [DynamicReactionUser] = fields.filter { $0.number == 2 }.compactMap { field in
            let reaction = ProtobufMessage.fields(field.bytes)
            let user = reaction.pbMessage(1)
            let mid = user.pbNumber(1)
            if mid <= 0 { return nil }
            return DynamicReactionUser(
                mid: mid,
                name: user.pbText(2),
                face: user.pbText(3),
                action: reaction.pbText(3)
            )
        }
        let hasMore = fields.pbNumber(4) == 1
        return DynamicReactionPage(title: fields.pbText(1), users: users, offset: fields.pbText(3), hasMore: hasMore)
    }
}