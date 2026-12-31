import Foundation

/// 视频笔记分享文本（适配上游 VideoNoteSharePolicy）
enum VideoNoteSharePolicy {
    static func buildText(title: String, document: VideoNoteDocument, bvid: String? = nil, videoTitle: String? = nil, isDraft: Bool = false) -> String {
        var lines: [String] = []
        let resolvedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !resolvedTitle.isEmpty { lines.append(resolvedTitle) }
        if isDraft { lines.append("AI 整理草稿，分享前还可以继续改。") }
        let body = VideoNoteContentCodec.toPlainText(document)
        if !body.isEmpty { lines.append(body) }
        if let videoTitle, !videoTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            lines.append("来自视频：\(videoTitle)")
        }
        if let bvid, !bvid.isEmpty {
            lines.append("https://www.bilibili.com/video/\(bvid)")
        }
        return lines.joined(separator: "\n")
    }
}
