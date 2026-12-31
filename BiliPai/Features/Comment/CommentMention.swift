import Foundation

/// 上游 video/viewmodel/CommentMention.kt 的 Swift 对照：@ 提及位置/文本匹配与编辑后提及列表重算（UTF-16 偏移）。
struct CommentMention: Equatable, Codable {
    let start: Int
    let name: String
    let uid: Int64

    var end: Int { start + 1 + name.utf16.count }

    func matches(_ text: String) -> Bool {
        if uid <= 0 || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
        let ns = text as NSString
        let target = "@" + name
        let targetLength = target.utf16.count
        if start < 0 || start + targetLength > ns.length { return false }
        if ns.substring(with: NSRange(location: start, length: targetLength)) != target { return false }
        let endOffset = start + targetLength
        if endOffset == ns.length { return true }
        let next = ns.substring(with: NSRange(location: endOffset, length: 1))
        return next.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

func editCommentMentions(mentions: [CommentMention], before: String, after: String, cursor: Int, selected: [MentionSearchUser] = []) -> [CommentMention] {
    if selected.isEmpty && (mentions.isEmpty || before == after) { return mentions }
    let beforeUnits = Array(before.utf16)
    let afterUnits = Array(after.utf16)
    let beforeLength = beforeUnits.count
    let afterLength = afterUnits.count
    let cursorClamped = min(max(cursor, 0), min(beforeLength, afterLength))
    var prefix = 0
    while prefix < cursorClamped && beforeUnits[prefix] == afterUnits[prefix] { prefix += 1 }
    var suffix = 0
    while suffix < min(beforeLength, afterLength) - prefix && beforeUnits[beforeLength - 1 - suffix] == afterUnits[afterLength - 1 - suffix] { suffix += 1 }
    let insertedLength = selected.reduce(0) { $0 + (($1.name ?? "").utf16.count + 2) }
    let insertedStart = cursorClamped - insertedLength
    var updated: [CommentMention] = []
    for old in mentions {
        let moved: CommentMention
        if old.end <= prefix { moved = old }
        else if old.start >= beforeLength - suffix { moved = CommentMention(start: old.start + afterLength - beforeLength, name: old.name, uid: old.uid) }
        else { continue }
        if !selected.isEmpty && moved.end > insertedStart && moved.start < cursorClamped { continue }
        if moved.matches(after) { updated.append(moved) }
    }
    var offset = insertedStart
    for user in selected {
        let mention = CommentMention(start: offset, name: user.name ?? "", uid: Int64(user.uid?.value ?? 0))
        if mention.matches(after) { updated.append(mention) }
        offset = mention.end + 1
    }
    return selected.isEmpty ? updated : updated.sorted { $0.start < $1.start }
}