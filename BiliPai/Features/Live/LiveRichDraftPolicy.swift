import Foundation

/// 上游 LiveRichDraftPolicy.kt 的 Swift 对照：直播富文本草稿编辑投影、回复前缀剥离与残缺表情标记清理。
struct LiveDraftRange: Equatable {
    var start: Int
    var end: Int
}

struct LiveTextFieldValue: Equatable {
    var text: String
    var selection: LiveDraftRange
    var composition: LiveDraftRange? = nil
}

struct LiveRichDraftEdit: Equatable {
    let value: LiveTextFieldValue
    let clearReply: Bool
}

enum LiveRichDraftPolicy {
    static func projectLiveRichDraftEdit(previous: LiveTextFieldValue, edited: LiveTextFieldValue, replyPrefix: String, emoteKeys: Set<String>) -> LiveRichDraftEdit {
        let displayed = replyPrefix + previous.text
        let prefixLength = replyPrefix.count
        let prefixIntact = edited.text.hasPrefix(replyPrefix)
        let withoutReply: LiveTextFieldValue
        if prefixIntact {
            withoutReply = removeLiveDraftRanges(edited, ranges: [0..<prefixLength])
        } else {
            withoutReply = removeLiveEditedTokenRemainders(previous: displayed, edited: edited, tokens: [0..<prefixLength], includeLeadingInsertion: true)
        }
        let normalized: LiveTextFieldValue
        if withoutReply.composition != nil || previous.composition != nil {
            normalized = withoutReply
        } else {
            var offset = 0
            var tokens: [Range<Int>] = []
            for (part, emote) in LiveDraftPreviewPolicy.splitLiveMessageEmotes(text: previous.text, keys: emoteKeys) {
                let start = offset
                offset += part.count
                if emote { tokens.append(start..<offset) }
            }
            normalized = removeLiveEditedTokenRemainders(previous: previous.text, edited: withoutReply, tokens: tokens, includeLeadingInsertion: false)
        }
        return LiveRichDraftEdit(value: normalized, clearReply: prefixLength > 0 && !prefixIntact)
    }

    private static func removeLiveEditedTokenRemainders(previous: String, edited: LiveTextFieldValue, tokens: [Range<Int>], includeLeadingInsertion: Bool = false) -> LiveTextFieldValue {
        if previous == edited.text { return edited }
        let prevChars = Array(previous)
        let editedChars = Array(edited.text)
        var start = 0
        while start < min(prevChars.count, editedChars.count) && prevChars[start] == editedChars[start] { start += 1 }
        var suffix = 0
        while suffix < min(prevChars.count, editedChars.count) - start && prevChars[prevChars.count - 1 - suffix] == editedChars[editedChars.count - 1 - suffix] { suffix += 1 }
        let oldEnd = prevChars.count - suffix
        let newEnd = editedChars.count - suffix
        let delta = newEnd - oldEnd
        var leftovers: [Range<Int>] = []
        for token in tokens where !token.isEmpty {
            let end = token.upperBound
            let touched: Bool
            if oldEnd == start {
                touched = start >= token.lowerBound + (includeLeadingInsertion ? 0 : 1) && start < end
            } else {
                touched = start < end && oldEnd > token.lowerBound
            }
            if touched {
                if token.lowerBound < start { leftovers.append(token.lowerBound..<start) }
                if end > oldEnd { leftovers.append((oldEnd + delta)..<(end + delta)) }
            }
        }
        return removeLiveDraftRanges(edited, ranges: leftovers)
    }

    private static func removeLiveDraftRanges(_ value: LiveTextFieldValue, ranges: [Range<Int>]) -> LiveTextFieldValue {
        let valid = ranges.filter { !$0.isEmpty }.sorted { $0.lowerBound < $1.lowerBound }
        if valid.isEmpty { return value }
        func offset(_ index: Int) -> Int {
            let removed = valid.reduce(0) { partial, range in
                partial + min(max(index - range.lowerBound, 0), range.upperBound - range.lowerBound)
            }
            return max(index - removed, 0)
        }
        let chars = Array(value.text)
        let text = String(chars.enumerated().compactMap { index, char in valid.contains(where: { $0.contains(index) }) ? nil : char })
        var composition: LiveDraftRange? = nil
        if let comp = value.composition {
            let overlaps = valid.contains(where: { $0.lowerBound < comp.end && $0.upperBound > comp.start })
            if !overlaps { composition = LiveDraftRange(start: offset(comp.start), end: offset(comp.end)) }
        }
        return LiveTextFieldValue(text: text, selection: LiveDraftRange(start: offset(value.selection.start), end: offset(value.selection.end)), composition: composition)
    }
}