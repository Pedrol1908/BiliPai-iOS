import Foundation

enum SubtitleExportFormat: String {
    case srt, vtt
    var fileExtension: String { rawValue }
    var title: String { self == .srt ? "SRT" : "VTT" }
}

/// 字幕导出为 SRT / WebVTT（在线 CC 字幕与本地导入字幕均可导出）
enum SubtitleExportCodec {
    private static func time(_ seconds: Double, separator: String) -> String {
        let totalMs = max(0, Int((seconds * 1000).rounded()))
        let ms = totalMs % 1000
        let totalSec = totalMs / 1000
        let s = totalSec % 60
        let m = (totalSec / 60) % 60
        let h = totalSec / 3600
        return String(format: "%02d:%02d:%02d\(separator)%03d", h, m, s, ms)
    }

    private static func cues(entries: [SubtitleEntry], localCues: [LocalSubtitleCue]) -> [(start: Double, end: Double, text: String)] {
        var result: [(start: Double, end: Double, text: String)] = []
        for entry in entries {
            guard let from = entry.from, let to = entry.to, let content = entry.content, !content.isEmpty, to >= from else { continue }
            result.append((from, to, content))
        }
        for cue in localCues {
            guard !cue.text.isEmpty, cue.end >= cue.start else { continue }
            result.append((cue.start, cue.end, cue.text))
        }
        return result.sorted { $0.start < $1.start }
    }

    static func encodeSRT(entries: [SubtitleEntry], localCues: [LocalSubtitleCue]) -> String {
        let list = cues(entries: entries, localCues: localCues)
        guard !list.isEmpty else { return "" }
        return list.enumerated().map { index, cue in
            "\(index + 1)\n\(time(cue.start, separator: ",")) --> \(time(cue.end, separator: ","))\n\(cue.text)"
        }.joined(separator: "\n\n") + "\n"
    }

    static func encodeVTT(entries: [SubtitleEntry], localCues: [LocalSubtitleCue]) -> String {
        let list = cues(entries: entries, localCues: localCues)
        guard !list.isEmpty else { return "" }
        let body = list.enumerated().map { index, cue in
            "\(index + 1)\n\(time(cue.start, separator: ".")) --> \(time(cue.end, separator: "."))\n\(cue.text)"
        }.joined(separator: "\n\n")
        return "WEBVTT\n\n" + body + "\n"
    }
}
