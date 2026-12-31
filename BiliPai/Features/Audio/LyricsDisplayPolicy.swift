import Foundation

/// 上游 LyricsDisplayPolicy.kt 的 Swift 对照：歌词展示投影、活跃行/稳定行、卡拉OK词尾钳制与伪副行过滤。
struct LyricDisplaySpan: Equatable {
    var text: String = ""
}

struct LyricDisplayLine: Equatable {
    var startTimeMs: Int64 = 0
    var text: String = ""
    var spans: [LyricDisplaySpan] = []
    var translations: [String] = []
    var romanization: String? = nil
}

struct LyricDisplayDocument: Equatable {
    var lines: [LyricDisplayLine] = []
}

struct LyricDisplayWord: Equatable {
    var startMs: Int64 = 0
    var endMs: Int64 = 0
    var text: String = ""
}

enum LyricsDisplayPolicy {
    private static let decorationCharacters = CharacterSet(charactersIn: "♪♫ \t")

    static func resolveLyricsDisplayDocument(document: LyricDisplayDocument?, showTranslations: Bool) -> LyricDisplayDocument? {
        guard let document = document else { return nil }
        let lines = document.lines.map { line -> LyricDisplayLine in
            let trimmedText = line.text.trimmingCharacters(in: .whitespacesAndNewlines)
            let startDecorated = trimmedText.hasPrefix("♪") || trimmedText.hasPrefix("♫")
            let endDecorated = trimmedText.hasSuffix("♪") || trimmedText.hasSuffix("♫")
            let text = trimmedText.trimmingCharacters(in: decorationCharacters)
            let spans: [LyricDisplaySpan]
            if !text.isEmpty && (startDecorated || endDecorated) {
                let first = line.spans.firstIndex(where: { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
                let last = line.spans.lastIndex(where: { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
                spans = line.spans.enumerated().compactMap { index, span in
                    var spanText = span.text
                    if index == first && startDecorated { spanText = spanText.trimmingCharacters(in: decorationCharacters) }
                    if index == last && endDecorated { spanText = spanText.trimmingCharacters(in: decorationCharacters) }
                    return spanText.isEmpty ? nil : LyricDisplaySpan(text: spanText)
                }
            } else { spans = line.spans }
            var updated = line
            updated.text = (!text.isEmpty && (startDecorated || endDecorated)) ? text : line.text
            updated.spans = spans
            updated.translations = showTranslations ? line.translations : []
            updated.romanization = showTranslations ? line.romanization : nil
            return updated
        }
        return LyricDisplayDocument(lines: lines)
    }

    static func resolveLastStartedLyricIndex(lines: [LyricDisplayLine], positionMs: Int64) -> Int {
        if lines.isEmpty { return -1 }
        if positionMs < lines[0].startTimeMs { return 0 }
        var candidate = 0
        for index in lines.indices {
            if lines[index].startTimeMs <= positionMs { candidate = index } else { break }
        }
        return candidate
    }

    static func resolveStableLyricIndex(lines: [LyricDisplayLine], positionMs: Int64, previousIndex: Int, backwardHysteresisMs: Int64 = 220) -> Int {
        if lines.isEmpty { return -1 }
        let raw = resolveLastStartedLyricIndex(lines: lines, positionMs: positionMs)
        if previousIndex < 0 || previousIndex > lines.count - 1 { return raw }
        if raw >= previousIndex { return raw }
        let previousStart = lines[previousIndex].startTimeMs
        return positionMs + backwardHysteresisMs >= previousStart ? previousIndex : raw
    }

    static func normalizeLyricWordTiming(words: [LyricDisplayWord], lineEndMs: Int64) -> [LyricDisplayWord] {
        if words.isEmpty { return words }
        return words.enumerated().map { index, word in
            let nextStart = index + 1 < words.count ? words[index + 1].startMs : nil
            let maxEnd = nextStart ?? lineEndMs
            let end = min(max(word.endMs, word.startMs + 1), max(maxEnd, word.startMs + 1))
            var updated = word
            updated.endMs = end
            return updated
        }
    }

    static func needsPhoneticAnnotation(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            let v = scalar.value
            return (0x3040...0x309F).contains(v) || (0x30A0...0x30FF).contains(v) || (0xAC00...0xD7AF).contains(v) || (0x1100...0x11FF).contains(v) || (0x3130...0x318F).contains(v)
        }
    }

    private static func normalizePseudoLine(_ value: String) -> String {
        let ignore = CharacterSet(charactersIn: "♪♫，。？！、,.?!\"'“”‘’")
        return String(value.unicodeScalars.filter { !CharacterSet.whitespacesAndNewlines.contains($0) && !ignore.contains($0) })
    }

    static func isPseudoSecondaryLine(primaryText: String, secondaryText: String) -> Bool {
        let secondary = secondaryText.trimmingCharacters(in: .whitespacesAndNewlines)
        if secondary.isEmpty { return true }
        if secondary.contains("♪") || secondary.contains("♫") { return true }
        let unwrapped = secondary.trimmingCharacters(in: decorationCharacters)
        if !unwrapped.isEmpty && unwrapped.count < secondary.count { return true }
        let primary = primaryText.trimmingCharacters(in: .whitespacesAndNewlines)
        if primary.isEmpty { return false }
        if primary == secondary || primary == unwrapped { return true }
        let a = normalizePseudoLine(primary)
        let b = normalizePseudoLine(secondary)
        if a.isEmpty || b.isEmpty { return false }
        if a == b { return true }
        let shorter = min(a.count, b.count)
        if shorter < 6 { return false }
        let aChars = Array(a), bChars = Array(b)
        var matches = 0
        for index in 0..<shorter where aChars[index] == bChars[index] { matches += 1 }
        return Float(matches) / Float(shorter) >= 0.82
    }

    static func resolveDisplaySecondaryRows(primaryText: String, translation: String?, romanization: String?, showTranslation: Bool) -> (String?, String?) {
        if !showTranslation { return (nil, nil) }
        let displayTranslation: String?
        if let translation = translation?.trimmingCharacters(in: .whitespacesAndNewlines), !translation.isEmpty, !isPseudoSecondaryLine(primaryText: primaryText, secondaryText: translation) { displayTranslation = translation } else { displayTranslation = nil }
        let displayRomanization: String?
        if let romanization = romanization?.trimmingCharacters(in: .whitespacesAndNewlines), !romanization.isEmpty, needsPhoneticAnnotation(primaryText), !isPseudoSecondaryLine(primaryText: primaryText, secondaryText: romanization) { displayRomanization = romanization } else { displayRomanization = nil }
        return (displayTranslation, displayRomanization)
    }
}