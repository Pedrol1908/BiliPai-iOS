import Foundation

/// 上游 DanmakuEmoticonMapper.kt 的 Swift 对照：直播弹幕表情映射与 [xxx] 文本分段（对应 Compose AnnotatedString 解析）。
enum DanmakuEmoticonSegment: Equatable {
    case text(String)
    case inlineContent(id: String, tag: String)
}

final class DanmakuEmoticonMapper {
    static let shared = DanmakuEmoticonMapper()
    private let lock = NSLock()
    private var map: [String: String] = [:]
    private let regex = try! NSRegularExpression(pattern: "\\[(.*?)\\]")

    var emoticonMap: [String: String] {
        lock.lock(); defer { lock.unlock() }
        return map
    }

    /// 合并现有数据，防止清空通用表情。
    func update(_ newMap: [String: String]) {
        lock.lock(); defer { lock.unlock() }
        map.merge(newMap) { _, new in new }
    }

    func parse(_ text: String, map explicitMap: [String: String]? = nil) -> [DanmakuEmoticonSegment] {
        if text.isEmpty { return [] }
        let currentMap = explicitMap ?? emoticonMap
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        var segments: [DanmakuEmoticonSegment] = []
        var lastIndex = 0
        for match in matches {
            let start = match.range.location
            let end = match.range.location + match.range.length
            if start > lastIndex {
                segments.append(.text(ns.substring(with: NSRange(location: lastIndex, length: start - lastIndex))))
            }
            let tag = ns.substring(with: match.range)
            let keyRange = match.range(at: 1)
            let key = keyRange.location != NSNotFound ? ns.substring(with: keyRange) : ""
            if currentMap[tag] != nil || currentMap[key] != nil {
                segments.append(.inlineContent(id: tag, tag: tag))
            } else {
                segments.append(.text(tag))
            }
            lastIndex = end
        }
        if lastIndex < ns.length { segments.append(.text(ns.substring(from: lastIndex))) }
        return segments
    }
}