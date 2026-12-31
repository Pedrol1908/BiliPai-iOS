import Foundation

/// 上游 halcyon/HalcyonLyricModels.kt 的 Swift 对照：Halcyon 歌词行/词模型、primaryEndMs、当前行索引、可见文本与装饰副歌词判定。
struct LyricWord: Equatable, Codable {
    var text: String
    var startMs: Int64
    var endMs: Int64
}

struct HalcyonLyricLine: Equatable, Codable {
    var timeMs: Int64
    var text: String
    var words: [LyricWord] = []
    var translation: String? = nil
    var pronunciation: String? = nil
    var pronunciationWords: [LyricWord] = []
    var agent: String? = nil
    var agentName: String? = nil
    var backgroundText: String? = nil
    var backgroundWords: [LyricWord] = []
    var backgroundTranslation: String? = nil
    var backgroundStartMs: Int64? = nil
    var backgroundEndMs: Int64? = nil
    var isTtml: Bool = false
    var endMs: Int64? = nil
    var isOpeningMetadata: Bool = false
}

let LEADING_ZERO_LYRIC_SUPPRESSION_MS: Int64 = 750

struct LyricIndexResult: Equatable {
    let index: Int
    let suppressedLeadingZero: Bool
}

struct MiniLyricLinePresentation: Equatable {
    var showPrimaryText: Bool = true
    var showTranslation: Bool = true
    var showPronunciation: Bool = false
    var showBackgroundText: Bool = true
}

extension HalcyonLyricLine {
    private func normalizedDuetText() -> String {
        var combined = text
        if let backgroundText, !backgroundText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { combined += backgroundText }
        return combined.lowercased().replacingOccurrences(of: "\\s+", with: "", options: .regularExpression)
    }

    private func preservesPrimaryOverlapWith(nextLine: HalcyonLyricLine?, sungEndMs: Int64) -> Bool {
        guard let nextLine else { return false }
        if sungEndMs <= nextLine.timeMs { return false }
        guard let currentAgent = agent?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !currentAgent.isEmpty else { return false }
        guard let nextAgent = nextLine.agent?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !nextAgent.isEmpty else { return false }
        if currentAgent == nextAgent { return false }
        if !((currentAgent == "v1" && nextAgent == "v2") || (currentAgent == "v2" && nextAgent == "v1")) { return false }
        let currentText = normalizedDuetText(), nextText = nextLine.normalizedDuetText()
        return !currentText.isEmpty && currentText == nextText
    }

    func primaryEndMs(nextLine: HalcyonLyricLine? = nil, nextLineStartMs: Int64? = nil, fallbackDurationMs: Int64 = 4_000) -> Int64 {
        let resolvedNext = nextLineStartMs ?? nextLine?.timeMs
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let backgroundText, !backgroundText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let backgroundOnlyEnd = backgroundEndMs ?? backgroundWords.map(\.endMs).max() ?? endMs ?? resolvedNext ?? (timeMs + fallbackDurationMs)
            let capped: Int64
            if let resolvedNext, backgroundOnlyEnd > resolvedNext { capped = resolvedNext } else { capped = backgroundOnlyEnd }
            return max(capped, timeMs + 1)
        }
        let mainWordEnd = words.map(\.endMs).max()
        let backgroundWordEnd = backgroundWords.map(\.endMs).max()
        let backgroundTimedEnd = [backgroundEndMs, backgroundWordEnd].compactMap { $0 }.max()
        let mainEnd: Int64?
        if let mainWordEnd, let backgroundTimedEnd { mainEnd = max(mainWordEnd, backgroundTimedEnd) }
        else if let mainWordEnd { mainEnd = mainWordEnd }
        else if let backgroundTimedEnd { mainEnd = backgroundTimedEnd }
        else { mainEnd = endMs }
        let cappedEnd: Int64?
        if resolvedNext == nil { cappedEnd = mainEnd }
        else if mainEnd == nil { cappedEnd = resolvedNext }
        else if let mainEnd, let resolvedNext, mainEnd > resolvedNext && !preservesPrimaryOverlapWith(nextLine: nextLine, sungEndMs: mainWordEnd ?? backgroundTimedEnd ?? mainEnd) { cappedEnd = resolvedNext }
        else { cappedEnd = mainEnd }
        return max(cappedEnd ?? (timeMs + fallbackDurationMs), timeMs + 1)
    }

    func hasVisibleLyricText() -> Bool {
        let fields: [String?] = [text, translation, pronunciation, backgroundText, backgroundTranslation]
        if fields.contains(where: { ($0 ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }) { return true }
        return words.contains { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } || pronunciationWords.contains { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } || backgroundWords.contains { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

func currentLyricIndexAt(positionMs: Int64, lyrics: [HalcyonLyricLine], suppressLeadingZero: Bool) -> LyricIndexResult {
    if lyrics.isEmpty { return LyricIndexResult(index: -1, suppressedLeadingZero: false) }
    var index = -1
    for i in stride(from: lyrics.count - 1, through: 0, by: -1) {
        let line = lyrics[i]
        if !line.hasVisibleLyricText() { continue }
        let nextLine = i + 1 < lyrics.count ? lyrics[i + 1] : nil
        let endMs = line.primaryEndMs(nextLine: nextLine)
        if positionMs >= line.timeMs && positionMs < endMs { index = i; break }
    }
    if index == -1 {
        for i in stride(from: lyrics.count - 1, through: 0, by: -1) {
            let line = lyrics[i]
            if !line.hasVisibleLyricText() { continue }
            if positionMs >= line.timeMs { index = i; break }
        }
    }
    let shouldSuppress = suppressLeadingZero && index >= 0 && lyrics[index].timeMs == 0 && positionMs >= 0 && positionMs < LEADING_ZERO_LYRIC_SUPPRESSION_MS
    return LyricIndexResult(index: shouldSuppress ? -1 : index, suppressedLeadingZero: shouldSuppress)
}

func isDecorativeSecondary(primary: String, secondary: String) -> Bool {
    let s = secondary.trimmingCharacters(in: .whitespacesAndNewlines)
    if s.isEmpty { return true }
    if s.contains("♪") || s.contains("♫") { return true }
    func normalize(_ value: String) -> String {
        let ignored = Set<Character>("♪♫，。？！、,.?!\"'“”")
        return String(value.filter { !$0.isWhitespace && !ignored.contains($0) })
    }
    let a = normalize(primary), b = normalize(s)
    return !a.isEmpty && a == b
}

func resolveLyricPageFocusOffsetRatio(_ upperAlignmentRatio: Float) -> Float {
    min(max(upperAlignmentRatio, 0), 1)
}