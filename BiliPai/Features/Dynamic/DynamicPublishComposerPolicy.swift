import Foundation

/// 上游 dynamic/components/DynamicPublishComposer.kt 的 Swift 对照：动态发布编辑器（最多 18 图、token 追加/替换与编辑时按起止位置迁移、富文本问题区间同步平移或剔除）。
let MAX_DYNAMIC_IMAGES = 18

func appendDynamicComposerTokenSpec(text: String, token: String) -> String {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return token }
    return text + (text.hasSuffix(" ") ? "" : " ") + token
}

func replaceDynamicComposerTokensSpec(tokens: [(start: Int, length: Int, text: String)], editStart: Int, oldEnd: Int, insertedLength: Int) -> [(start: Int, length: Int, text: String)] {
    let delta = insertedLength - (oldEnd - editStart)
    return tokens.compactMap { token in
        let end = token.start + token.length
        if end <= editStart { return token }
        if token.start >= oldEnd { return (token.start + delta, token.length, token.text) }
        let overlapStart = max(token.start, editStart)
        let overlapEnd = min(end, oldEnd)
        if overlapStart == token.start && overlapEnd == end { return nil }
        if overlapStart == token.start { return (token.start, token.length - (overlapEnd - overlapStart), token.text) }
        if overlapEnd == end { return (token.start, token.length - (overlapEnd - overlapStart), token.text) }
        return token
    }
}

func updateDynamicComposerTokensSpec(old: String, new: String, tokens: [(start: Int, length: Int, text: String)]) -> [(start: Int, length: Int, text: String)] {
    let prefix = zip(old, new).prefix(while: { $0 == $1 }).count
    let oldChars = Array(old), newChars = Array(new)
    var suffix = 0
    while suffix < oldChars.count - prefix && suffix < newChars.count - prefix && oldChars[oldChars.count - 1 - suffix] == newChars[newChars.count - 1 - suffix] { suffix += 1 }
    let oldEnd = oldChars.count - suffix
    let inserted = newChars.count - suffix - prefix
    return replaceDynamicComposerTokensSpec(tokens: tokens, editStart: prefix, oldEnd: oldEnd, insertedLength: inserted)
}

func updateDynamicRichTextIssuesSpec(issues: [(start: Int, length: Int, message: String)], oldStart: Int, oldEnd: Int, insertedLength: Int) -> [(start: Int, length: Int, message: String)] {
    let delta = insertedLength - (oldEnd - oldStart)
    return issues.compactMap { issue in
        let end = issue.start + issue.length
        if end <= oldStart { return issue }
        if issue.start >= oldEnd { return (issue.start + delta, issue.length, issue.message) }
        return nil
    }
}