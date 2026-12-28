import Foundation

extension BiliAPI {
    /// 空间图文列表（适配上游 gRPC SpaceOpusApi / OpusSpaceFlow）
    func spaceOpus(mid: Int, next: String = "", filter: String = "all") async throws -> SpaceOpusPage {
        let request = ProtobufWriter.message { w in
            w.int64(1, Int64(mid))
            w.message(3) { sub in
                sub.int32(1, 20)
                sub.string(2, next)
            }
            w.string(4, filter)
        }
        let payload = try await grpc.request(
            path: "/bilibili.app.dynamic.v2.Opus/OpusSpaceFlow",
            message: request
        )
        return Self.parseSpaceOpusReply(payload)
    }

    private static func parseSpaceOpusReply(_ data: Data) -> SpaceOpusPage {
        let fields = ProtobufMessage.fields(data)
        let items: [SpaceOpusItem] = fields.filter { $0.number == 1 }.compactMap { field in
            let item = ProtobufMessage.fields(field.bytes)
            let content = item.pbMessage(4)
            if content.isEmpty { return nil }
            let id = item.pbNumber(2)
            let paragraphText = content.pbMessage(5).pbMessage(3).pbMessages(1).map { node -> String in
                let t = node.pbText(2)
                return t.isEmpty ? node.pbMessage(3).pbText(1) : t
            }.joined()
            let description = item.pbMessage(3).pbMessages(6).map { node -> String in
                let t = node.pbText(1)
                return t.isEmpty ? node.pbText(10) : t
            }.joined()
            let stats: [String] = [content.pbMessage(3), content.pbMessage(4)].compactMap { stat -> String? in
                let text = stat.pbText(2)
                if text.isEmpty { return nil }
                switch stat.pbNumber(1) {
                case 1: return text + "播放"
                case 2: return text + "弹幕"
                case 5: return text + "阅读"
                case 6: return text + "点赞"
                case 7: return text + "评论"
                case 8: return text + "收藏"
                case 9: return text + "硬币"
                default: return text
                }
            }
            let picture = content.pbMessage(1)
            let cover = coverFrom(picture)
            var darkCover = coverFrom(content.pbMessage(7))
            if darkCover == nil {
                let t = picture.pbText(6)
                if !t.isEmpty {
                    darkCover = SpaceOpusCover(url: t, width: Int(picture.pbNumber(2)), height: Int(picture.pbNumber(3)))
                }
            }
            let title = paragraphText.isEmpty ? description : paragraphText
            return SpaceOpusItem(id: id, title: title, cover: cover, darkCover: darkCover, displayStats: stats, jumpURL: "https://www.bilibili.com/opus/\(id)")
        }
        let collections: [SpaceOpusCollection] = fields.pbMessage(3).pbMessages(2).map { entry in
            let info = entry.pbMessage(1)
            let title = info.pbMessage(2).pbMessages(1).map { $0.pbText(1) }.joined()
            return SpaceOpusCollection(id: info.pbNumber(1), title: title, cover: entry.pbText(2), subtitle: entry.pbText(4))
        }
        let next = fields.pbMessage(2).pbText(1)
        return SpaceOpusPage(items: items, next: next, collections: collections)
    }

    private static func coverFrom(_ fields: [ProtobufField]) -> SpaceOpusCover? {
        let url = fields.pbText(1)
        guard !url.isEmpty else { return nil }
        return SpaceOpusCover(url: url, width: Int(fields.pbNumber(2)), height: Int(fields.pbNumber(3)))
    }
}