import Foundation

/// 上游 DanmakuContentSegments.kt 的 Swift 对照：弹幕文本与表情标记分段。
struct DanmakuContentSegment: Equatable { let content: String; let isEmoticon: Bool }

enum DanmakuContentSegments {
    static func resolve(text: String, enableEmoticon: Bool, messageEmotes: [String: String], roomEmotes: [String: String]) -> [DanmakuContentSegment] {
        if !enableEmoticon { return [DanmakuContentSegment(content: text, isEmoticon: false)] }
        let messageKeys = Set(messageEmotes.filter { !$0.key.isEmpty && !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.keys)
        if messageKeys.contains(text) { return [DanmakuContentSegment(content: text, isEmoticon: true)] }
        let escapedKeys = messageKeys.sorted { $0.count > $1.count }.map { NSRegularExpression.escapedPattern(for: $0) }
        let pattern = (escapedKeys + ["\\[(.*?)\\]"]).joined(separator: "|")
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [DanmakuContentSegment(content: text, isEmoticon: false)] }
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        var segments: [DanmakuContentSegment] = []
        var offset = 0
        for match in matches {
            if match.range.location > offset {
                segments.append(DanmakuContentSegment(content: ns.substring(with: NSRange(location: offset, length: match.range.location - offset)), isEmoticon: false))
            }
            let token = ns.substring(with: match.range)
            var bare = token
            if bare.hasPrefix("[") { bare.removeFirst() }
            if bare.hasSuffix("]") { bare.removeLast() }
            let key: String?
            if messageKeys.contains(token) { key = token }
            else if messageKeys.contains(bare) { key = bare }
            else if let room = roomEmotes[token], !room.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { key = token }
            else if let room = roomEmotes[bare], !room.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { key = bare }
            else { key = nil }
            segments.append(DanmakuContentSegment(content: key ?? token, isEmoticon: key != nil))
            offset = match.range.location + match.range.length
        }
        if offset < ns.length { segments.append(DanmakuContentSegment(content: ns.substring(from: offset), isEmoticon: false)) }
        return segments
    }
}