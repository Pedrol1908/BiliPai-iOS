import Foundation

/// 上游 LyricsWordAlignmentPolicy.kt 的 Swift 对照：逐字歌词行配对、分段线性时间映射与字幕词时间按字符分配。
struct LyricAlignSpan: Equatable {
    var text: String = ""
    var startTimeMs: Int64 = 0
    var endTimeMs: Int64 = 0
}

struct LyricAlignLine: Equatable {
    var startTimeMs: Int64 = 0
    var endTimeMs: Int64 = 0
    var text: String = ""
    var translations: [String] = []
    var romanization: String? = nil
    var spans: [LyricAlignSpan] = []
}

struct LyricAlignDocument: Equatable {
    var offsetMs: Int64 = 0
    var lines: [LyricAlignLine] = []
}

enum LyricsWordAlignmentPolicy {
    private static let lineMatchToleranceMs: Int64 = 3000

    static func align(musicLyrics: LyricAlignDocument, subtitleLyrics: LyricAlignDocument) -> LyricAlignDocument {
        let pairs = matchLinePairs(musicLines: musicLyrics.lines, subtitleLines: subtitleLyrics.lines)
        let mapping = buildTimeMapper(pairs: pairs, musicLines: musicLyrics.lines, subtitleLines: subtitleLyrics.lines)
        let lines = musicLyrics.lines.map { line -> LyricAlignLine in
            let mappedStart = mapping(line.startTimeMs)
            let mappedEnd = max(mapping(line.endTimeMs), mappedStart + 1)
            var mapped = line
            mapped.startTimeMs = mappedStart
            mapped.endTimeMs = mappedEnd
            if !line.spans.isEmpty {
                mapped.spans = line.spans.map { span in
                    let start = mapping(span.startTimeMs)
                    let end = max(mapping(span.endTimeMs), start)
                    var updated = span
                    updated.startTimeMs = start
                    updated.endTimeMs = end
                    return updated
                }
            } else {
                mapped.spans = distributeAcrossSubtitleWords(musicLine: line, subtitleLines: subtitleLyrics.lines, mapping: mapping)
            }
            return mapped
        }
        return LyricAlignDocument(offsetMs: musicLyrics.offsetMs + subtitleLyrics.offsetMs, lines: lines)
    }

    private static func normalizeForMatch(_ text: String) -> String {
        let ignored = CharacterSet(charactersIn: "♪♫，。？！、,.?!\"'“”‘’")
        return String(text.lowercased().unicodeScalars.filter { !CharacterSet.whitespacesAndNewlines.contains($0) && !ignored.contains($0) })
    }

    private static func lyricLinesMatch(_ a: String, _ b: String) -> Bool {
        let na = normalizeForMatch(a)
        let nb = normalizeForMatch(b)
        if na.isEmpty || nb.isEmpty { return false }
        return na == nb || na.contains(nb) || nb.contains(na)
    }

    private static func matchLinePairs(musicLines: [LyricAlignLine], subtitleLines: [LyricAlignLine]) -> [(Int64, Int64)] {
        var pairs: [(Int64, Int64)] = []
        var subtitleCursor = 0
        for musicLine in musicLines {
            var bestIndex = -1
            var bestDelta = lineMatchToleranceMs
            if subtitleCursor < subtitleLines.count {
                for index in subtitleCursor..<subtitleLines.count {
                    let delta = abs(subtitleLines[index].startTimeMs - musicLine.startTimeMs)
                    if delta <= bestDelta && lyricLinesMatch(musicLine.text, subtitleLines[index].text) {
                        bestDelta = delta
                        bestIndex = index
                    }
                    if subtitleLines[index].startTimeMs > musicLine.startTimeMs + lineMatchToleranceMs { break }
                }
            }
            if bestIndex >= 0 {
                pairs.append((musicLine.startTimeMs, subtitleLines[bestIndex].startTimeMs))
                subtitleCursor = bestIndex + 1
            }
        }
        return pairs
    }

    private static func buildTimeMapper(pairs: [(Int64, Int64)], musicLines: [LyricAlignLine], subtitleLines: [LyricAlignLine]) -> (Int64) -> Int64 {
        if pairs.count >= 2 {
            let sorted = pairs.sorted { $0.0 < $1.0 }
            let first = sorted[0]
            let last = sorted[sorted.count - 1]
            return { time in
                if time <= first.0 { return time - first.0 + first.1 }
                if time >= last.0 { return time - last.0 + last.1 }
                var upperIndex = sorted.firstIndex(where: { $0.0 >= time }) ?? 0
                if upperIndex <= 0 { upperIndex = 1 }
                let lower = sorted[upperIndex - 1]
                let upper = sorted[upperIndex]
                let span = max(upper.0 - lower.0, 1)
                let progress = Double(time - lower.0) / Double(span)
                return lower.1 + Int64(Double(upper.1 - lower.1) * progress)
            }
        }
        if pairs.count == 1 {
            let pair = pairs[0]
            return { time in time - pair.0 + pair.1 }
        }
        let musicStarts = musicLines.map { $0.startTimeMs }.sorted()
        let subtitleStarts = subtitleLines.map { $0.startTimeMs }.sorted()
        if musicStarts.isEmpty || subtitleStarts.isEmpty || musicStarts.count != subtitleStarts.count { return { time in time } }
        let offsets = zip(musicStarts, subtitleStarts).map { $1 - $0 }.sorted()
        let medianOffset = offsets[offsets.count / 2]
        return { time in time + medianOffset }
    }

    private static func distributeAcrossSubtitleWords(musicLine: LyricAlignLine, subtitleLines: [LyricAlignLine], mapping: (Int64) -> Int64) -> [LyricAlignSpan] {
        let text = musicLine.text
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return [] }
        let mappedStart = mapping(musicLine.startTimeMs)
        let mappedEnd = max(mapping(musicLine.endTimeMs), mappedStart + 1)
        var target: LyricAlignLine? = nil
        var bestOverlap: Int64 = 0
        for line in subtitleLines {
            if line.spans.isEmpty { continue }
            let overlap = min(mappedEnd, line.endTimeMs) - max(mappedStart, line.startTimeMs)
            if overlap > 0 && overlap > bestOverlap { bestOverlap = overlap; target = line }
        }
        guard let target = target else { return [] }
        let wordSpans = target.spans.compactMap { span -> LyricAlignSpan? in
            let start = max(span.startTimeMs, mappedStart)
            let end = min(span.endTimeMs, mappedEnd)
            if end > start && !span.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return LyricAlignSpan(text: span.text, startTimeMs: start, endTimeMs: end)
            }
            return nil
        }.sorted { $0.startTimeMs < $1.startTimeMs }
        if wordSpans.isEmpty { return [] }
        let totalChars = max(wordSpans.reduce(0) { $0 + $1.text.count }, 1)
        func timeAtCharacter(_ position: Double) -> Int64 {
            var consumed = 0
            for span in wordSpans {
                let next = consumed + span.text.count
                if position <= Double(next) {
                    let fraction = min(max((position - Double(consumed)) / Double(max(span.text.count, 1)), 0), 1)
                    return span.startTimeMs + Int64(Double(span.endTimeMs - span.startTimeMs) * fraction)
                }
                consumed = next
            }
            return wordSpans[wordSpans.count - 1].endTimeMs
        }
        let chars = Array(text)
        return chars.enumerated().map { index, character in
            let start = timeAtCharacter(Double(index) * Double(totalChars) / Double(max(chars.count, 1)))
            let end = timeAtCharacter(Double(index + 1) * Double(totalChars) / Double(max(chars.count, 1)))
            return LyricAlignSpan(text: String(character), startTimeMs: start, endTimeMs: max(start, end))
        }
    }
}