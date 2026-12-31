import Foundation

/// 上游 LiveDanmakuDraftPolicy.kt 的 Swift 对照：直播弹幕草稿选中文本替换为表情标记并重置光标/组合区。
struct LiveEmoticonInsertItem: Equatable {
    var emoji: String = ""
}

enum LiveDraftError: Error, Equatable {
    case tooLong, invalidEmoji
}

enum LiveDanmakuDraftPolicy {
    static func insertLiveTextEmoticon(draft: LiveTextFieldValue, item: LiveEmoticonInsertItem, maxLength: Int) -> Result<LiveTextFieldValue, LiveDraftError> {
        if item.emoji.isEmpty { return .failure(.invalidEmoji) }
        let chars = Array(draft.text)
        let start = min(max(draft.selection.start, 0), chars.count)
        let end = min(max(draft.selection.end, start), chars.count)
        let remaining = String(chars[..<start] + chars[end...])
        if remaining.count + item.emoji.count > maxLength { return .failure(.tooLong) }
        let newText = String(chars[..<start]) + item.emoji + String(chars[end...])
        let cursor = start + item.emoji.count
        return .success(LiveTextFieldValue(text: newText, selection: LiveDraftRange(start: cursor, end: cursor), composition: nil))
    }
}