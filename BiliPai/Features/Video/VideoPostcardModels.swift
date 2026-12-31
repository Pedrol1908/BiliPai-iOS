import Foundation

/// 上游 VideoPostcardModels.kt 的 Swift 对照：台词明信片模板/草稿/渲染配置、文案清洗、邻近弹幕选择与笔记区块。
enum VideoPostcardTemplate: String, CaseIterable, Equatable {
    case cinema, polaroid, atmosphere

    var label: String {
        switch self {
        case .cinema: return "电影胶片"
        case .polaroid: return "相纸明信片"
        case .atmosphere: return "流光卡片"
        }
    }
}

struct VideoPostcardDraft: Equatable {
    var imageUri: String
    var videoTitle: String
    var upName: String
    var positionMs: Int64
    var initialQuote: String
    var danmakuCandidates: [String]
    var capturedAtMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
}

struct VideoPostcardRenderConfig: Equatable {
    var template: VideoPostcardTemplate = .cinema
    var quoteText: String = ""
    var moodNote: String = ""
    var showMetadata: Bool = true
}

enum VideoPostcardPolicy {
    static func sanitizePostcardLine(_ text: String, maxChars: Int = 96) -> String {
        let normalized = text
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "[ \t]+", with: " ", options: .regularExpression)
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
        if normalized.count <= maxChars { return normalized }
        let limit = max(maxChars - 1, 1)
        let prefix = String(normalized.prefix(limit)).trimmingCharacters(in: .whitespacesAndNewlines)
        return prefix + "…"
    }

    static func resolvePostcardInitialQuote(primarySubtitle: String?, secondarySubtitle: String?, nearbyDanmaku: [String] = []) -> String {
        let primary = primarySubtitle.map { sanitizePostcardLine($0, maxChars: 72) } ?? ""
        let secondary = secondarySubtitle.map { sanitizePostcardLine($0, maxChars: 72) } ?? ""
        if !primary.isEmpty && !secondary.isEmpty && primary != secondary { return sanitizePostcardLine(primary + "\n" + secondary, maxChars: 110) }
        if !primary.isEmpty { return primary }
        if !secondary.isEmpty { return secondary }
        return nearbyDanmaku.first.map { sanitizePostcardLine($0, maxChars: 72) } ?? ""
    }

    static func selectNearbyPostcardDanmaku(candidates: [(Int64, String)], positionMs: Int64, windowMs: Int64 = 5_000, limit: Int = 6) -> [String] {
        if candidates.isEmpty || limit <= 0 { return [] }
        let safePosition = max(positionMs, 0)
        var seen = Set<String>()
        var results: [(Int64, String)] = []
        for (timeMs, rawText) in candidates {
            let distance = abs(timeMs - safePosition)
            if distance > windowMs { continue }
            let cleaned = sanitizePostcardLine(rawText, maxChars: 48).replacingOccurrences(of: "\n", with: " ")
            if cleaned.count < 2 { continue }
            results.append((distance, cleaned))
        }
        results.sort { $0.0 < $1.0 }
        var output: [String] = []
        for (_, text) in results {
            if seen.insert(text).inserted { output.append(text) }
            if output.count >= limit { break }
        }
        return output
    }

    static func formatPostcardTimestamp(positionMs: Int64) -> String {
        let totalSeconds = max(positionMs / 1000, 0)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 { return String(format: "%d:%02d:%02d", Int(hours), Int(minutes), Int(seconds)) }
        return String(format: "%02d:%02d", Int(minutes), Int(seconds))
    }

    private static func formatNoteTimestamp(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        if hours > 0 { return String(format: "%d:%02d:%02d", hours, minutes, secs) }
        return String(format: "%02d:%02d", minutes, secs)
    }

    static func buildPostcardNoteBlocks(quote: String, moodNote: String, positionMs: Int64, cid: Int64, pageIndex: Int, cidCount: Int) -> [VideoNoteBlock] {
        let seconds = Int(max(positionMs / 1000, 0))
        let cleanedQuote = sanitizePostcardLine(quote, maxChars: 160)
        let cleanedMood = sanitizePostcardLine(moodNote, maxChars: 160)
        var blocks: [VideoNoteBlock] = [
            .timestamp(seconds: seconds, cid: Int(cid), index: max(pageIndex, 0), cidCount: max(cidCount, 1), label: formatNoteTimestamp(seconds))
        ]
        if !cleanedQuote.isEmpty { blocks.append(.quote(cleanedQuote)) }
        if !cleanedMood.isEmpty { blocks.append(.text(cleanedMood, VideoNoteTextStyle())) }
        return blocks
    }
}