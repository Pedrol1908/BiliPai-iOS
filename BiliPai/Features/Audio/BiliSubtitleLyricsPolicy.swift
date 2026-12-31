import Foundation

/// 上游 BiliSubtitleLyricsPolicy.kt 的 Swift 对照：B站字幕转歌词文档、主副字幕对齐、歌词/字幕取舍与时间轴对齐评分。
struct SubtitleWord: Equatable {
    var text: String = ""
    var startMs: Int64 = 0
    var endMs: Int64 = 0
}

struct SubtitleCue: Equatable {
    var content: String = ""
    var startMs: Int64 = 0
    var endMs: Int64 = 0
    var words: [SubtitleWord] = []
}

struct BiliLyricDocument: Equatable {
    var lines: [LyricAlignLine]
    var offsetMs: Int64 = 0
    var source: String = ""
    var manuallySelected: Bool = false
    var metadata: [String: String] = [:]
}

enum BiliSubtitleLyricsPolicy {
    private static let alignmentMinimumScore = 0.45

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

    private static func distributeTextEvenly(text: String, startMs: Int64, endMs: Int64) -> [LyricAlignSpan] {
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return [] }
        let durationMs = max(endMs - startMs, 0)
        if durationMs <= 0 { return [] }
        let chars = Array(text)
        let stepMs = Double(durationMs) / Double(chars.count)
        var cursor = Double(startMs)
        return chars.map { character in
            let spanStart = cursor
            cursor += stepMs
            return LyricAlignSpan(text: String(character), startTimeMs: Int64(spanStart), endTimeMs: Int64(cursor))
        }
    }

    static func convertSubtitlesToLyricDocument(primaryCues: [SubtitleCue], secondaryCues: [SubtitleCue] = [], isAiGenerated: Bool = false, languageLabel: String? = nil) -> BiliLyricDocument? {
        let validPrimary = primaryCues.filter { !$0.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.endMs > $0.startMs }
        if validPrimary.isEmpty { return nil }
        let lines = validPrimary.map { cue -> LyricAlignLine in
            let translation = secondaryCues.first(where: { sec in
                !sec.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && max(cue.startMs, sec.startMs) < min(cue.endMs, sec.endMs)
            })?.content.trimmingCharacters(in: .whitespacesAndNewlines)
            let wordSpans = cue.words.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.endMs > $0.startMs }.map { word in
                LyricAlignSpan(text: word.text, startTimeMs: word.startMs, endTimeMs: word.endMs)
            }
            let spans = wordSpans.isEmpty ? distributeTextEvenly(text: cue.content.trimmingCharacters(in: .whitespacesAndNewlines), startMs: cue.startMs, endMs: cue.endMs) : wordSpans
            return LyricAlignLine(startTimeMs: cue.startMs, endTimeMs: cue.endMs, text: cue.content.trimmingCharacters(in: .whitespacesAndNewlines), translations: (translation?.isEmpty ?? true) ? [] : [translation!], romanization: nil, spans: spans)
        }
        let typeLabel = isAiGenerated ? "AI 字幕" : "B站字幕"
        let trimmedLabel = languageLabel?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let displayLabel = trimmedLabel.isEmpty ? typeLabel : trimmedLabel
        return BiliLyricDocument(lines: lines, offsetMs: 0, source: "bilibili", manuallySelected: false, metadata: ["source_type": isAiGenerated ? "ai_subtitle" : "cc_subtitle", "label": displayLabel])
    }

    static func resolveEffectiveLyrics(musicLyrics: BiliLyricDocument?, subtitleLyrics: BiliLyricDocument?) -> BiliLyricDocument? {
        if let music = musicLyrics, !music.lines.isEmpty { return music }
        if let subtitle = subtitleLyrics, !subtitle.lines.isEmpty { return subtitle }
        return nil
    }

    static func scoreTimelineAlignment(reference: BiliLyricDocument, candidate: BiliLyricDocument) -> Double {
        if reference.lines.isEmpty || candidate.lines.isEmpty { return 0 }
        let toleranceMs: Int64 = 1500
        var offsets: [Int64] = []
        var usedIndices = Set<Int>()
        for line in reference.lines {
            var nearest: Int? = nil
            var bestDelta: Int64 = Int64.max
            for index in candidate.lines.indices where !usedIndices.contains(index) {
                let delta = abs(candidate.lines[index].startTimeMs - line.startTimeMs)
                if delta <= toleranceMs && delta < bestDelta && lyricLinesMatch(line.text, candidate.lines[index].text) {
                    bestDelta = delta
                    nearest = index
                }
            }
            if let nearest = nearest {
                offsets.append(candidate.lines[nearest].startTimeMs - line.startTimeMs)
                usedIndices.insert(nearest)
            }
        }
        if offsets.isEmpty { return 0 }
        let coverage = Double(offsets.count) / Double(max(reference.lines.count, candidate.lines.count))
        if coverage < 0.5 { return 0 }
        let avgAbsOffset = offsets.reduce(0.0) { $0 + Double(abs($1)) } / Double(offsets.count)
        let compactness = 1.0 - min(max(avgAbsOffset / Double(toleranceMs), 0), 1)
        return min(max(coverage * 0.75 + compactness * 0.25, 0), 1)
    }

    static func resolveEffectiveLyricsWithAlignment(musicLyrics: BiliLyricDocument?, subtitleLyrics: BiliLyricDocument?) -> BiliLyricDocument? {
        guard let music = musicLyrics, !music.lines.isEmpty else { return resolveEffectiveLyrics(musicLyrics: nil, subtitleLyrics: subtitleLyrics) }
        if music.manuallySelected || music.source == "manual" { return music }
        guard let subtitle = subtitleLyrics, !subtitle.lines.isEmpty else { return resolveEffectiveLyrics(musicLyrics: music, subtitleLyrics: nil) }
        let alignment = scoreTimelineAlignment(reference: subtitle, candidate: music)
        if alignment < alignmentMinimumScore { return subtitle }
        let aligned = LyricsWordAlignmentPolicy.align(musicLyrics: LyricAlignDocument(offsetMs: music.offsetMs, lines: music.lines), subtitleLyrics: LyricAlignDocument(offsetMs: subtitle.offsetMs, lines: subtitle.lines))
        return BiliLyricDocument(lines: aligned.lines, offsetMs: aligned.offsetMs, source: music.source, manuallySelected: music.manuallySelected, metadata: music.metadata)
    }

    static func resolveSourceLabel(_ document: BiliLyricDocument?) -> String {
        guard let document = document else { return "" }
        switch document.source {
        case "bilibili": return document.metadata["label"] ?? "B站字幕"
        case "local": return "本地"
        case "netease": return "网易云音乐"
        case "qqMusic": return "QQ音乐"
        case "kugou": return "酷狗音乐"
        case "manual": return "本地/手动"
        default: return document.metadata["label"] ?? ""
        }
    }
}