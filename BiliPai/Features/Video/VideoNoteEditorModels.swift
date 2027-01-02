import Foundation

/// 视频笔记编辑器文档模型（原 Features/Video/VideoNoteModels.swift，重命名文件与类型以避免与 Core/Models/VideoNoteModels.swift 的同名文件及 VideoNoteBlock 枚举冲突）。
struct VideoNoteEditorBlock: Equatable {
    enum Kind: Equatable { case text, quote, timestamp }
    var kind: Kind = .text
    var text: String = ""
    var bold: Bool = false
    var highlight: Bool = false
    var unorderedList: Bool = false
    var seconds: Int64 = 0
    var cid: Int64 = 0
    var index: Int = 0
    var cidCount: Int = 0
    var italic: Bool = false
    var underline: Bool = false
    var strikethrough: Bool = false
    var label: String = ""

    static func makeText(_ text: String, bold: Bool = false, highlight: Bool = false, unorderedList: Bool = false) -> VideoNoteEditorBlock {
        VideoNoteEditorBlock(kind: .text, text: text, bold: bold, highlight: highlight, unorderedList: unorderedList)
    }

    static func makeQuote(text: String) -> VideoNoteEditorBlock {
        VideoNoteEditorBlock(kind: .quote, text: text)
    }

    static func makeTimestamp(seconds: Int64, cid: Int64, index: Int, cidCount: Int) -> VideoNoteEditorBlock {
        VideoNoteEditorBlock(kind: .timestamp, seconds: seconds, cid: cid, index: index, cidCount: cidCount)
    }
}

struct VideoNoteEditorDocument: Equatable {
    var title: String
    var blocks: [VideoNoteEditorBlock]
}

func hasVideoNoteBodyContent(_ document: VideoNoteEditorDocument) -> Bool {
    document.blocks.contains { block in
        switch block.kind {
        case .text, .quote: return !block.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .timestamp: return true
        }
    }
}
