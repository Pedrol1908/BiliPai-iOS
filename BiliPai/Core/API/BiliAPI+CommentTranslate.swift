import Foundation

extension BiliAPI {
    /// 翻译评论（适配上游 CommentGrpcRepository.translateReply / Reply/TranslateReply）
    func translateReply(type: Int, oid: Int, rpid: Int) async throws -> String? {
        let request = ProtobufWriter.message { w in
            w.int64(1, Int64(type))
            w.int64(2, Int64(oid))
            w.packedInt64(3, [Int64(rpid)])
        }
        let payload = try await grpc.request(
            path: "/bilibili.main.community.reply.v1.Reply/TranslateReply",
            message: request
        )
        return Self.parseTranslatedReply(payload, targetRpid: Int64(rpid))
    }

    /// 响应字段 1 为 map<int64, ReplyInfo>：entry.key=rpid，ReplyInfo 字段 17=translatedContent，Content 字段 1=message
    static func parseTranslatedReply(_ data: Data, targetRpid: Int64) -> String? {
        for field in ProtobufMessage.fields(data) where field.number == 1 {
            let entry = ProtobufMessage.fields(field.bytes)
            guard entry.pbNumber(1) == targetRpid else { continue }
            let replyInfo = entry.pbMessage(2)
            let message = replyInfo.pbMessage(17).pbText(1)
            guard !message.isEmpty else { return nil }
            return message
                .replacingOccurrences(of: "&amp;", with: "&")
                .replacingOccurrences(of: "&lt;", with: "<")
                .replacingOccurrences(of: "&gt;", with: ">")
                .replacingOccurrences(of: "&quot;", with: "\"")
                .replacingOccurrences(of: "&#39;", with: "'")
        }
        return nil
    }
}
