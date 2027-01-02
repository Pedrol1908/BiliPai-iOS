import Foundation

/// 上游 share/ContentDynamicShareSheet.kt 的 Swift 对照：内容转发到动态面板（@ 提及编辑、转发评论、字数限制、发送中禁用、转发来源与关闭）。
struct ContentDynamicShareSheetSpec: Equatable {
    var visible: Bool
    var repostText: String
    var mentions: [String]
    var maxLength: Int = 1000
    var isSending: Bool
    var canSend: Bool
    var includesSourceCard: Bool = true
}

func resolveContentDynamicShareSheetSpec(visible: Bool, text: String, mentions: [String], isSending: Bool) -> ContentDynamicShareSheetSpec {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    return ContentDynamicShareSheetSpec(visible: visible, repostText: text, mentions: mentions, isSending: isSending, canSend: visible && !isSending && trimmed.count <= 1000)
}

func resolveEditedMentions(_ mentions: [String], removing name: String) -> [String] { mentions.filter { $0 != name } }

func shouldClearContentDynamicShareDraftAfterSend(succeeded: Bool) -> Bool { succeeded }