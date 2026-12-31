import Foundation

/// 上游 video/subtitle/SubtitleDocumentCodec.kt 的 Swift 对照：字幕文档格式/身份、正偏移时间换算、字节解码与 JSON/VTT/SRT 编解码。
enum SubtitleDocumentFormat: String, CaseIterable, Equatable {
    case json, webVTT, srt

    var fileExtension: String {
        switch self { case .json: return "json"; case .webVTT: return "vtt"; case .srt: return "srt" }
    }

    var mimeType: String {
        switch self { case .json: return "application/json"; case .webVTT: return "text/vtt"; case .srt: return "application/x-subrip" }
    }
}

struct SubtitleDocumentIdentity: Equatable {
    let bvid: String
    let cid: Int64
}

enum SubtitleDocumentError: Error, Equatable {
    case noValidCues
}

/// 正偏移延后字幕显示，与屏幕上拖动位置无关。
func subtitlePositionForOffset(positionMs: Int64, offsetMs: Int64) -> Int64 {
    positionMs - offsetMs
}

func subtitleDocumentResultBelongsTo(request: SubtitleDocumentIdentity, current: SubtitleDocumentIdentity) -> Bool {
    request == current && !request.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && request.cid > 0
}

func decodeSubtitleDocument(bytes: Data) -> String {
    let bytesArray = [UInt8](bytes.prefix(2))
    var decoded: String
    if bytesArray.count >= 2 && bytesArray[0] == 0xFF && bytesArray[1] == 0xFE {
        decoded = String(data: bytes, encoding: .utf16LittleEndian) ?? ""
    } else if bytesArray.count >= 2 && bytesArray[0] == 0xFE && bytesArray[1] == 0xFF {
        decoded = String(data: bytes, encoding: .utf16BigEndian) ?? ""
    } else {
        decoded = String(data: bytes, encoding: .utf8) ?? ""
    }
    if decoded.hasPrefix("\u{FEFF}") { decoded.removeFirst() }
    return decoded
}

private func parseSubtitleJSONCues(_ raw: String) -> [SubtitleCue] {
    guard let data = raw.data(using: .utf8),
          let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let body = object["body"] as? [[String: Any]] else { return [] }
    return body.compactMap { entry in
        guard let content = entry["content"] as? String else { return nil }
        let from = (entry["from"] as? NSNumber)?.doubleValue ?? 0
        let to = (entry["to"] as? NSNumber)?.doubleValue ?? 0
        return SubtitleCue(content: content, startMs: Int64((from * 1000).rounded()), endMs: Int64((to * 1000).rounded()))
    }
}

private func parseASSTime(_ text: String) -> Int64? {
    let parts = text.split(separator: ":").map(String.init)
    guard parts.count == 3, let hours = Int64(parts[0]), let minutes = Int64(parts[1]) else { return nil }
    let secondParts = parts[2].split(separator: ".", maxSplits: 1).map(String.init)
    guard let seconds = Int64(secondParts[0]) else { return nil }
    let centis: Int64 = secondParts.count > 1 ? (Int64(String(secondParts[1].prefix(2))) ?? 0) : 0
    return hours * 3_600_000 + minutes * 60_000 + seconds * 1000 + centis * 10
}

private func parseASSCues(_ raw: String) -> [SubtitleCue] {
    var cues: [SubtitleCue] = []
    for line in raw.components(separatedBy: "\n") {
        guard line.hasPrefix("Dialogue:") else { continue }
        let fields = line.dropFirst("Dialogue:".count).split(separator: ",", maxSplits: 9, omittingEmptySubsequences: false).map(String.init)
        guard fields.count >= 10, let start = parseASSTime(fields[1].trimmingCharacters(in: .whitespaces)), let end = parseASSTime(fields[2].trimmingCharacters(in: .whitespaces)) else { continue }
        var text = fields[9]
            .replacingOccurrences(of: "\\N", with: "\n")
            .replacingOccurrences(of: "\\n", with: "\n")
        text = text.replacingOccurrences(of: "\\{[^}]*\\}", with: "", options: .regularExpression)
        if end > start && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            cues.append(SubtitleCue(content: text, startMs: start, endMs: end))
        }
    }
    return cues
}

func parseSubtitleDocument(fileName: String, source: String) throws -> [SubtitleCue] {
    var raw = source
    if raw.hasPrefix("\u{FEFF}") { raw.removeFirst() }
    raw = raw.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
    let lowerName = fileName.lowercased()
    let ext = lowerName.contains(".") ? String(lowerName[lowerName.index(after: lowerName.lastIndex(of: ".")!)...]) : ""
    let trimmedStart = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    var cues: [SubtitleCue]
    if ["json", "bcc"].contains(ext) || trimmedStart.hasPrefix("{") {
        cues = parseSubtitleJSONCues(raw)
    } else if ["ass", "ssa"].contains(ext) || raw.range(of: "[Events]", options: .caseInsensitive) != nil {
        cues = parseASSCues(raw)
    } else if ext == "vtt" || trimmedStart.uppercased().hasPrefix("WEBVTT") {
        cues = SubtitleParser.parse(raw).map { SubtitleCue(content: $0.text, startMs: Int64(($0.start * 1000).rounded()), endMs: Int64(($0.end * 1000).rounded())) }
    } else {
        cues = SubtitleParser.parse(raw).map { SubtitleCue(content: $0.text, startMs: Int64(($0.start * 1000).rounded()), endMs: Int64(($0.end * 1000).rounded())) }
    }
    cues = cues.filter { $0.endMs > $0.startMs && !$0.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.sorted { $0.startMs < $1.startMs }
    if cues.isEmpty { throw SubtitleDocumentError.noValidCues }
    return cues
}

func encodeSubtitleDocument(cues: [SubtitleCue], format: SubtitleDocumentFormat) -> String {
    switch format {
    case .json:
        let body: [[String: Any]] = cues.map { cue in
            ["from": Double(cue.startMs) / 1000.0, "to": Double(cue.endMs) / 1000.0, "content": cue.content]
        }
        let object: [String: Any] = ["body": body]
        guard let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]), let text = String(data: data, encoding: .utf8) else { return "" }
        return text
    case .webVTT, .srt:
        var output = format == .webVTT ? "WEBVTT\n\n" : ""
        for (index, cue) in cues.enumerated() {
            if format == .srt { output += "\(index + 1)\n" }
            output += formatSubtitleTimestamp(ms: cue.startMs, format: format) + " --> " + formatSubtitleTimestamp(ms: cue.endMs, format: format) + "\n"
            if format == .webVTT {
                let escaped = cue.content.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
                output += escaped + "\n\n"
            } else {
                output += cue.content + "\n\n"
            }
        }
        return output
    }
}

private func formatSubtitleTimestamp(ms: Int64, format: SubtitleDocumentFormat) -> String {
    let time = Int(max(ms, 0))
    let separator = format == .srt ? "," : "."
    return String(format: "%02d:%02d:%02d%@%03d", time / 3_600_000, time / 60_000 % 60, time / 1000 % 60, separator, time % 1000)
}