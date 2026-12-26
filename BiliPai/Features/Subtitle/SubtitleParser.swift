import Foundation

struct LocalSubtitleCue: Identifiable {
    let id = UUID()
    let start: TimeInterval
    let end: TimeInterval
    let text: String

    func contains(_ time: TimeInterval) -> Bool { time >= start && time <= end }
}

/// SRT / VTT 本地字幕解析，支持 HH:MM:SS,mmm 与 HH:MM:SS.mmm 时间轴
enum SubtitleParser {
    static func parse(_ raw: String) -> [LocalSubtitleCue] {
        let text = raw.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
        let blocks = text.components(separatedBy: "\n\n")
        var cues: [LocalSubtitleCue] = []
        for block in blocks {
            let lines = block.split(separator: "\n", omittingEmptySubsequences: true).map(String.init)
            guard let timeLine = lines.first(where: { $0.contains("-->") }) else { continue }
            let parts = timeLine.components(separatedBy: "-->")
            guard parts.count == 2,
                  let start = parseTime(parts[0].trimmingCharacters(in: .whitespaces)),
                  let end = parseTime(parts[1].trimmingCharacters(in: .whitespaces).split(separator: " ").first.map(String.init) ?? "") else { continue }
            let content = lines.drop(while: { !$0.contains("-->") }).dropFirst().joined(separator: "\n")
                .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            guard !content.isEmpty else { continue }
            cues.append(LocalSubtitleCue(start: start, end: end, text: content))
        }
        return cues.sorted { $0.start < $1.start }
    }

    private static func parseTime(_ text: String) -> TimeInterval? {
        let cleaned = text.replacingOccurrences(of: ",", with: ".")
        let parts = cleaned.split(separator: ":").map(String.init)
        guard parts.count == 3, let h = Double(parts[0]), let m = Double(parts[1]), let s = Double(parts[2]) else { return nil }
        return h * 3600 + m * 60 + s
    }
}