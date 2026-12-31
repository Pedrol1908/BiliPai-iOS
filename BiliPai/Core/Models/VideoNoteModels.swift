import Foundation

// MARK: - 视频笔记（适配上游 getPublicVideoNoteList / PublicVideoNoteInfoResponse）
struct VideoNoteAuthor: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
}

struct VideoNote: Codable, Identifiable {
    var id: Int { cvid?.value ?? 0 }
    let cvid: FlexibleInt?
    let title: String?
    let summary: String?
    let pubtime: String?
    let webUrl: String?
    let message: String?
    let author: VideoNoteAuthor?
}

struct VideoNoteListPayload: Codable {
    let list: [VideoNote]?
    let showPublicNote: Bool?
    let message: String?
}

// MARK: - 私有视频笔记（适配上游 VideoNoteResponse.kt / VideoNoteModels.kt）
struct VideoNoteTagData: Codable {
    let cid: FlexibleInt?
    let status: FlexibleInt?
    let index: FlexibleInt?
    let seconds: FlexibleInt?
    let pos: FlexibleInt?
}

struct VideoNoteArc: Codable {
    let oid: FlexibleInt?
    let oidType: FlexibleInt?
    let title: String?
    let pic: String?
    let status: FlexibleInt?
    let desc: String?

    enum CodingKeys: String, CodingKey {
        case oid, title, pic, status, desc
        case oidType = "oid_type"
    }
}

struct VideoNoteInfoData: Codable {
    let title: String?
    let summary: String?
    let content: String?
    let cidCount: FlexibleInt?
    let auditStatus: FlexibleInt?
    let pubStatus: FlexibleInt?
    let pubReason: String?
    let pubVersion: FlexibleInt?
    let forbidNoteEntrance: Bool?
    let tags: [VideoNoteTagData]?
    let arc: VideoNoteArc?

    enum CodingKeys: String, CodingKey {
        case title, summary, content, tags, arc
        case cidCount = "cid_count"
        case auditStatus = "audit_status"
        case pubStatus = "pub_status"
        case pubReason = "pub_reason"
        case pubVersion = "pub_version"
        case forbidNoteEntrance = "forbid_note_entrance"
    }
}

struct VideoNoteInfoResponse: Codable {
    let code: Int?
    let message: String?
    let data: VideoNoteInfoData?
}

struct VideoNoteArchiveListData: Codable {
    let noteIds: [String]?
    let snakeNoteIds: [String]?

    enum CodingKeys: String, CodingKey {
        case noteIds
        case snakeNoteIds = "note_ids"
    }

    var ids: [String] { noteIds ?? snakeNoteIds ?? [] }
}

struct VideoNoteArchiveListResponse: Codable {
    let code: Int?
    let message: String?
    let data: VideoNoteArchiveListData?
}

struct VideoNoteSaveData: Codable {
    let noteId: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case noteId = "note_id"
    }
}

struct VideoNoteSaveResponse: Codable {
    let code: Int?
    let message: String?
    let data: VideoNoteSaveData?
}

struct VideoNoteForbidData: Codable {
    let forbidNoteEntrance: Bool?

    enum CodingKeys: String, CodingKey {
        case forbidNoteEntrance = "forbid_note_entrance"
    }
}

struct VideoNoteForbidResponse: Codable {
    let code: Int?
    let message: String?
    let data: VideoNoteForbidData?
}

// MARK: - 笔记内容块与编解码（对齐上游 VideoNoteContentCodec / VideoNoteTagPolicy）
struct VideoNoteTextStyle: Equatable {
    var bold = false
    var highlight = false
    var unorderedList = false
    var italic = false
    var underline = false
    var strikethrough = false
}

enum VideoNoteBlock: Equatable {
    case text(String, VideoNoteTextStyle)
    case timestamp(seconds: Int, cid: Int, index: Int, cidCount: Int, label: String)
    case quote(String)

    var plainText: String {
        switch self {
        case .text(let text, _): return text
        case .quote(let text): return text
        case .timestamp(_, _, _, _, let label): return "[\(label)]"
        }
    }

    var isTimestamp: Bool {
        if case .timestamp = self { return true }
        return false
    }
}

struct VideoNoteDocument: Equatable {
    var title: String = ""
    var blocks: [VideoNoteBlock] = []
}

struct EncodedVideoNoteContent: Equatable {
    let content: String
    let tags: String
    let summary: String
    let contentLength: Int
}

enum VideoNoteContentCodec {
    static let highlightColor = "#fff359"

    static func formatTimestamp(_ seconds: Int) -> String {
        let safe = max(0, seconds)
        return String(format: "%02d:%02d", safe / 60, safe % 60)
    }

    static func toPlainText(_ document: VideoNoteDocument) -> String {
        document.blocks.map { $0.plainText }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func decode(title: String, content: String) -> VideoNoteDocument {
        guard let data = content.data(using: .utf8),
              let raw = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return VideoNoteDocument(title: title, blocks: [])
        }
        var blocks: [VideoNoteBlock] = []
        for item in raw {
            guard let insert = item["insert"] else { continue }
            let attrs = item["attributes"] as? [String: Any]
            if let text = insert as? String {
                if boolValue(attrs?["blockquote"]) {
                    let trimmed = text.hasSuffix("\n") ? String(text.dropLast()) : text
                    if !trimmed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        blocks.append(.quote(trimmed))
                    }
                } else if !text.isEmpty {
                    let style = VideoNoteTextStyle(
                        bold: boolValue(attrs?["bold"]),
                        highlight: (attrs?["background"] as? String) == highlightColor,
                        unorderedList: (attrs?["list"] as? String) == "bullet",
                        italic: boolValue(attrs?["italic"]),
                        underline: boolValue(attrs?["underline"]),
                        strikethrough: boolValue(attrs?["strike"])
                    )
                    blocks.append(.text(text, style))
                }
            } else if let dict = insert as? [String: Any], let tag = dict["tag"] as? [String: Any] {
                let seconds = intValue(tag["seconds"]) ?? 0
                let rawLabel = tag["title"] as? String ?? ""
                let label = rawLabel.isEmpty ? formatTimestamp(seconds) : rawLabel
                blocks.append(.timestamp(
                    seconds: seconds,
                    cid: intValue(tag["cid"]) ?? 0,
                    index: intValue(tag["index"]) ?? 0,
                    cidCount: max(1, intValue(tag["cidCount"]) ?? 1),
                    label: label
                ))
            }
        }
        return VideoNoteDocument(title: title, blocks: blocks)
    }

    static func encode(_ document: VideoNoteDocument) -> EncodedVideoNoteContent {
        var ops: [[String: Any]] = []
        var tags: [[String: Any]] = []
        for (blockIndex, block) in document.blocks.enumerated() {
            switch block {
            case .text(let text, let style):
                var attrs: [String: Any] = [:]
                if style.bold { attrs["bold"] = true }
                if style.highlight { attrs["background"] = highlightColor }
                if style.unorderedList { attrs["list"] = "bullet" }
                if style.italic { attrs["italic"] = true }
                if style.underline { attrs["underline"] = true }
                if style.strikethrough { attrs["strike"] = true }
                var insert = text
                if style.unorderedList && !insert.hasSuffix("\n") { insert += "\n" }
                var op: [String: Any] = ["insert": insert]
                if !attrs.isEmpty { op["attributes"] = attrs }
                ops.append(op)
            case .quote(let text):
                let insert = text.hasSuffix("\n") ? text : text + "\n"
                ops.append(["insert": insert, "attributes": ["blockquote": true]])
            case .timestamp(let seconds, let cid, let index, let cidCount, let label):
                let tag: [String: Any] = [
                    "cid": cid, "status": 0, "index": index, "seconds": seconds,
                    "cidCount": max(1, cidCount), "key": "\(index)", "title": label
                ]
                ops.append(["insert": ["tag": tag]])
                tags.append(["cid": cid, "status": 0, "index": index, "seconds": seconds, "pos": blockIndex])
            }
        }
        let plain = toPlainText(document)
        let summary = String(plain.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        return EncodedVideoNoteContent(
            content: serialize(ops),
            tags: serialize(tags),
            summary: summary,
            contentLength: plain.utf16.count
        )
    }

    private static func serialize(_ object: Any) -> String {
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.withoutEscapingSlashes]),
              let text = String(data: data, encoding: .utf8) else { return "[]" }
        return text
    }

    private static func intValue(_ any: Any?) -> Int? {
        if let number = any as? NSNumber { return number.intValue }
        if let text = any as? String { return Int(text) }
        return nil
    }

    private static func boolValue(_ any: Any?) -> Bool {
        if let number = any as? NSNumber { return number.boolValue }
        if let flag = any as? Bool { return flag }
        return false
    }
}
