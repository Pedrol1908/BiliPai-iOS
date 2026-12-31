import Foundation

/// 上游 CommentMentionInsertPolicy.kt 的 Swift 对照：识别 @ 查询并在光标处插入提及文本。
struct CommentMentionQuery: Equatable { let atIndex: Int; let query: String }

enum CommentMentionInsertPolicy {
    static func resolveActiveCommentMentionQuery(text: String, cursor: Int) -> CommentMentionQuery? {
        let ns = text as NSString
        let safeCursor = min(max(cursor, 0), ns.length)
        if safeCursor == 0 { return nil }
        let atRange = ns.range(of: "@", options: .backwards, range: NSRange(location: 0, length: safeCursor))
        if atRange.location == NSNotFound { return nil }
        let queryRange = NSRange(location: atRange.location + 1, length: safeCursor - atRange.location - 1)
        let query = ns.substring(with: queryRange)
        if query.contains(where: { $0.isWhitespace }) { return nil }
        return CommentMentionQuery(atIndex: atRange.location, query: query)
    }

    static func insertCommentMentionText(text: String, cursor: Int, mentionName: String) -> (String, NSRange) {
        insertCommentMentionsText(text: text, cursor: cursor, mentionNames: [mentionName])
    }

    static func insertCommentMentionsText(text: String, cursor: Int, mentionNames: [String]) -> (String, NSRange) {
        let ns = text as NSString
        let safeCursor = min(max(cursor, 0), ns.length)
        if mentionNames.isEmpty { return (text, NSRange(location: safeCursor, length: 0)) }
        let activeQuery = resolveActiveCommentMentionQuery(text: text, cursor: safeCursor)
        let start = activeQuery?.atIndex ?? safeCursor
        let insertText = mentionNames.map { "@\($0) " }.joined()
        let newText = ns.replacingCharacters(in: NSRange(location: start, length: safeCursor - start), with: insertText)
        return (newText, NSRange(location: start + (insertText as NSString).length, length: 0))
    }
}