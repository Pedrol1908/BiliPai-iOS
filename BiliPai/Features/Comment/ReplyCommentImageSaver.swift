import Foundation

/// 上游 ReplyCommentImageSaver.kt 的 Swift 对照：评论分享图片规格（作者/正文/精确时间与点赞/二维码地址/生成时间）。
struct ReplyCommentImageSpec: Equatable {
    let authorName: String
    let message: String
    let metadataText: String
    let qrUrl: String
    let footerText: String
    let generatedAtText: String
}

enum ReplyCommentImageSaver {
    static func buildSpec(authorName: String, message: String, likeCount: Int, ctimeSeconds: Int64, qrUrl: String, generatedAtMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> ReplyCommentImageSpec {
        let trimmedAuthor = authorName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        var metadataParts: [String] = []
        if ctimeSeconds > 0 {
            let timeFormatter = DateFormatter()
            timeFormatter.locale = Locale(identifier: "en_US_POSIX")
            timeFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let text = timeFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(ctimeSeconds)))
            if !text.isEmpty { metadataParts.append(text) }
        }
        if likeCount > 0 { metadataParts.append("\(likeCount)赞") }
        let generatedFormatter = DateFormatter()
        generatedFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        let generatedAt = generatedFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(generatedAtMillis) / 1000))
        return ReplyCommentImageSpec(authorName: trimmedAuthor.isEmpty ? "未知用户" : trimmedAuthor, message: trimmedMessage.isEmpty ? "（空评论）" : trimmedMessage, metadataText: metadataParts.joined(separator: " · "), qrUrl: qrUrl, footerText: "识别二维码，查看评论", generatedAtText: generatedAt)
    }
}