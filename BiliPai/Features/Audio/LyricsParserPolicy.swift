import Foundation

/// 上游 audio/lyrics/LyricsParser.kt 的 Swift 对照：SPL 歌词解析（4 条元数据/时间戳/行内时间戳正则、秒 0..59 校验与小数右补零取 3 位毫秒、同起点行去重合并/多行保留 spans 否则清空/显式结束取最大、行结束时间取显式/下一行/起点+10s 并钳≥起点、span 结束钳制与行结束过滤）。
let LYRIC_METADATA_PATTERN = #"^\[([A-Za-z]+):(.*)]$"#
let LYRIC_LEADING_TIMESTAMP_PATTERN = #"^(?:\[-?\d{1,3}:[-?\d]{1,2}(?:\.\d{1,6})?])+"#
let LYRIC_TIMESTAMP_PATTERN = #"\[(-?\d{1,3}):(-?\d{1,2})(?:\.(\d{1,6}))?]"#
let LYRIC_SPAN_TIMESTAMP_PATTERN = #"<(-?\d{1,3}):(-?\d{1,2})(?:\.(\d{1,6}))?>"#
let LYRIC_DEFAULT_LINE_DURATION_MS: Int64 = 10_000

struct LyricsParserSpanSpec: Equatable {
    let text: String
    let startTimeMs: Int64
    let endTimeMs: Int64
}

struct ParsedLyricRawLineSpec: Equatable {
    let startTimeMs: Int64
    let text: String
    let spans: [LyricsParserSpanSpec]
    let explicitEndTimeMs: Int64?
}

struct ParsedLyricSpansSpec: Equatable {
    let text: String
    let spans: [LyricsParserSpanSpec]
    let explicitEndTimeMs: Int64?
}

func parseLyricTimestampMsSpec(minutes: Int64?, seconds: Int64?, fraction: String) -> Int64? {
    guard let minutes = minutes, let seconds = seconds else { return nil }
    if seconds < 0 || seconds > 59 { return nil }
    var millis: Int64 = 0
    if !fraction.isEmpty {
        let padded = fraction.count >= 3 ? String(fraction.prefix(3)) : fraction + String(repeating: "0", count: 3 - fraction.count)
        guard let parsed = Int64(padded) else { return nil }
        millis = parsed
    }
    return minutes * 60_000 + seconds * 1_000 + millis
}

func mergeSimultaneousLyricLinesSpec(_ lines: [ParsedLyricRawLineSpec]) -> [ParsedLyricRawLineSpec] {
    var groups: [Int64: [ParsedLyricRawLineSpec]] = [:]
    for line in lines { groups[line.startTimeMs, default: []].append(line) }
    return groups.keys.sorted().compactMap { startTimeMs -> ParsedLyricRawLineSpec? in
        guard let simultaneous = groups[startTimeMs] else { return nil }
        var seenTexts = Set<String>()
        var distinct: [ParsedLyricRawLineSpec] = []
        for item in simultaneous where seenTexts.insert(item.text).inserted { distinct.append(item) }
        let mergedText = distinct.map { $0.text }.joined(separator: "\n")
        let spans = distinct.count == 1 ? distinct[0].spans : []
        let explicitEnd = simultaneous.compactMap { $0.explicitEndTimeMs }.max()
        return ParsedLyricRawLineSpec(startTimeMs: startTimeMs, text: mergedText, spans: spans, explicitEndTimeMs: explicitEnd)
    }
}

func resolveLyricLineEndTimeSpec(explicitEndTimeMs: Int64?, nextStartMs: Int64?, startTimeMs: Int64) -> Int64 {
    let candidate = explicitEndTimeMs ?? nextStartMs ?? (startTimeMs + LYRIC_DEFAULT_LINE_DURATION_MS)
    return max(candidate, startTimeMs)
}

func shouldKeepLyricSpanSpec(spanStartTimeMs: Int64, lineEndTimeMs: Int64) -> Bool {
    spanStartTimeMs < lineEndTimeMs
}

func resolveLyricSpanEndTimeMsSpec(spanStartTimeMs: Int64, spanEndTimeMs: Int64, lineEndTimeMs: Int64) -> Int64 {
    let resolved = spanEndTimeMs <= spanStartTimeMs ? lineEndTimeMs : min(spanEndTimeMs, lineEndTimeMs)
    return max(resolved, spanStartTimeMs)
}

func resolveLyricExplicitEndTimeMsSpec(lastSpanMatchEndsAtContentEnd: Bool, lastMatchTimestampMs: Int64?) -> Int64? {
    lastSpanMatchEndsAtContentEnd ? lastMatchTimestampMs : nil
}