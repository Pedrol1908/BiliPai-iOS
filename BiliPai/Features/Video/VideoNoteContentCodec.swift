import Foundation

/// 上游 video/note/VideoNoteEditorContentCodec.kt 的 Swift 对照：视频笔记编辑器文档与 Delta JSON 编解码、纯文本/摘要/标签生成。
struct EncodedVideoNoteEditorContent: Equatable {
    let content: String
    let tags: String
    let summary: String
    let contentLength: Int
}

private let VIDEO_NOTE_HIGHLIGHT_COLOR = "#fff359"

func formatVideoNoteTimestamp(_ seconds: Int64) -> String {
    let safe = max(seconds, 0)
    let hours = safe / 3600
    let minutes = (safe % 3600) / 60
    let secs = safe % 60
    if hours > 0 { return String(format: "%lld:%02lld:%02lld", hours, minutes, secs) }
    return String(format: "%02lld:%02lld", minutes, secs)
}

enum VideoNoteEditorContentCodec {
    static func decode(title: String, content: String) -> VideoNoteEditorDocument {
        var blocks: [VideoNoteEditorBlock] = []
        if let data = content.data(using: .utf8), let array = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
            for object in array {
                if let block = decodeBlock(object) { blocks.append(block) }
            }
        }
        return VideoNoteEditorDocument(title: title, blocks: blocks)
    }

    static func encode(document: VideoNoteEditorDocument) -> EncodedVideoNoteEditorContent {
        let ops = document.blocks.enumerated().map { encodeBlock(index: $0.offset, block: $0.element) }
        let data = (try? JSONSerialization.data(withJSONObject: ops, options: [])) ?? Data()
        let content = String(data: data, encoding: .utf8) ?? "[]"
        let timestampBlocks: [VideoNoteTimestampBlock] = document.blocks.compactMap { block in
            guard block.kind == .timestamp else { return nil }
            return VideoNoteTimestampBlock(cid: Int(block.cid), index: block.index, seconds: Int(block.seconds), pos: 0)
        }
        let tags = VideoNoteTagPolicy.encodeTags(blocks: timestampBlocks)
        let plainText = toPlainText(document)
        let summary = String(plainText.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        return EncodedVideoNoteEditorContent(content: content, tags: tags, summary: summary, contentLength: plainText.count)
    }

    static func toPlainText(_ document: VideoNoteEditorDocument) -> String {
        let joined = document.blocks.map { block -> String in
            switch block.kind {
            case .text, .quote: return block.text
            case .timestamp: return "[\(block.label)]"
            }
        }.joined()
        return joined.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func decodeBlock(_ object: [String: Any]) -> VideoNoteEditorBlock? {
        guard let insert = object["insert"] else { return nil }
        let attributes = object["attributes"] as? [String: Any]
        if let quote = attributes?["blockquote"] as? Bool, quote == true, let textValue = insert as? String {
            let text = textValue.hasSuffix("\n") ? String(textValue.dropLast()) : textValue
            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
            return VideoNoteEditorBlock(kind: .quote, text: text)
        }
        if let text = insert as? String {
            if text.isEmpty { return nil }
            var block = VideoNoteEditorBlock(kind: .text, text: text)
            block.bold = attributes?["bold"] as? Bool == true
            block.highlight = (attributes?["background"] as? String) == VIDEO_NOTE_HIGHLIGHT_COLOR
            block.unorderedList = (attributes?["list"] as? String) == "bullet"
            block.italic = attributes?["italic"] as? Bool == true
            block.underline = attributes?["underline"] as? Bool == true
            block.strikethrough = attributes?["strike"] as? Bool == true
            return block
        }
        guard let insertObject = insert as? [String: Any], let tag = insertObject["tag"] as? [String: Any] else { return nil }
        let seconds = (tag["seconds"] as? NSNumber)?.int64Value ?? Int64((tag["seconds"] as? String) ?? "") ?? 0
        let cid = (tag["cid"] as? NSNumber)?.int64Value ?? Int64((tag["cid"] as? String) ?? "") ?? 0
        let index = (tag["index"] as? NSNumber)?.intValue ?? Int((tag["index"] as? String) ?? "") ?? 0
        let cidCount = (tag["cidCount"] as? NSNumber)?.intValue ?? Int((tag["cidCount"] as? String) ?? "") ?? 1
        let rawTitle = (tag["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let label = rawTitle.isEmpty ? formatVideoNoteTimestamp(seconds) : rawTitle
        return VideoNoteEditorBlock(kind: .timestamp, text: "", seconds: seconds, cid: cid, index: index, cidCount: cidCount, label: label)
    }

    private static func encodeBlock(index: Int, block: VideoNoteEditorBlock) -> [String: Any] {
        switch block.kind {
        case .text:
            var attributes: [String: Any] = [:]
            if block.bold { attributes["bold"] = true }
            if block.highlight { attributes["background"] = VIDEO_NOTE_HIGHLIGHT_COLOR }
            if block.unorderedList { attributes["list"] = "bullet" }
            if block.italic { attributes["italic"] = true }
            if block.underline { attributes["underline"] = true }
            if block.strikethrough { attributes["strike"] = true }
            let text = block.unorderedList && !block.text.hasSuffix("\n") ? block.text + "\n" : block.text
            return attributes.isEmpty ? ["insert": text] : ["insert": text, "attributes": attributes]
        case .quote:
            let text = block.text.hasSuffix("\n") ? block.text : block.text + "\n"
            return ["insert": text, "attributes": ["blockquote": true]]
        case .timestamp:
            return ["insert": ["tag": ["cid": block.cid, "status": 0, "index": block.index, "seconds": block.seconds, "cidCount": max(block.cidCount, 1), "key": String(index), "title": block.label]]]
        }
    }
}