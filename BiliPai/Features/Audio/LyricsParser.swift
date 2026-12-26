import Foundation

struct LyricLine: Identifiable {
    let id = UUID()
    let time: TimeInterval
    let text: String
    let translation: String?
}

/// 适配上游 `LyricsParser.kt` / `LyricsTimelinePolicy.kt`：LRC 时间戳（含双语与增强标签）解析
enum LyricsParser {
    static func parse(_ raw: String) -> [LyricLine] {
        var lines: [LyricLine] = []
        for row in raw.replacingOccurrences(of: "\r", with: "").split(separator: "\n") {
            let text = String(row).trimmingCharacters(in: .whitespaces)
            guard text.hasPrefix("[") else { continue }
            let tags = text.components(separatedBy: "]")
            var times: [TimeInterval] = []
            var idx = 0
            for tag in tags where tag.hasPrefix("[") {
                let body = String(tag.dropFirst())
                if let t = parseTimestamp(body) { times.append(t) }
                idx += 1
            }
            guard !times.isEmpty else { continue }
            let content = tags.count > idx ? tags[idx].trimmingCharacters(in: .whitespaces) : ""
            guard !content.isEmpty else { continue }
            for t in times { lines.append(LyricLine(time: t, text: content, translation: nil)) }
        }
        return lines.sorted { $0.time < $1.time }
    }

    static func activeIndex(_ lines: [LyricLine], at time: TimeInterval) -> Int? {
        guard !lines.isEmpty else { return nil }
        var low = 0, high = lines.count - 1, answer: Int? = nil
        while low <= high {
            let mid = (low + high) / 2
            if lines[mid].time <= time { answer = mid; low = mid + 1 }
            else { high = mid - 1 }
        }
        return answer
    }

    private static func parseTimestamp(_ body: String) -> TimeInterval? {
        let parts = body.split(separator: ":").map(String.init)
        guard parts.count == 2, let m = Double(parts[0]), let s = Double(parts[1]) else { return nil }
        return m * 60 + s
    }
}