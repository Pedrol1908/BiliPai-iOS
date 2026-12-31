import Foundation

/// 上游 LyricsTimelinePolicy.kt 的 Swift 对照：歌词时间线归并、辅助歌词对齐、当前行二分与聚焦滚动偏移。
let LYRIC_AUXILIARY_ALIGNMENT_TOLERANCE_MS: Int64 = 650

struct LyricTimelineLine: Equatable, Codable {
    var startTimeMs: Int64
    var endTimeMs: Int64
    var text: String
    var translations: [String] = []
    var romanization: String? = nil
    var spans: [String] = []
}

struct LyricDocument: Equatable, Codable {
    var offsetMs: Int64 = 0
    var lines: [LyricTimelineLine] = []
}

enum LyricsTimelinePolicy {
    private static func uniquePreservingOrder(_ values: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for value in values where seen.insert(value).inserted { result.append(value) }
        return result
    }

    static func normalizeLyricTimeline(_ lines: [LyricTimelineLine]) -> [LyricTimelineLine] {
        if lines.isEmpty { return [] }
        var grouped: [Int64: [LyricTimelineLine]] = [:]
        for line in lines { grouped[line.startTimeMs, default: []].append(line) }
        var result: [LyricTimelineLine] = []
        for startTimeMs in grouped.keys.sorted() {
            guard let simultaneous = grouped[startTimeMs], !simultaneous.isEmpty else { continue }
            var seenTexts = Set<String>()
            var distinct: [LyricTimelineLine] = []
            for line in simultaneous where seenTexts.insert(line.text).inserted { distinct.append(line) }
            guard var representative = distinct.first else { continue }
            representative.startTimeMs = startTimeMs
            representative.endTimeMs = simultaneous.map { $0.endTimeMs }.max() ?? representative.endTimeMs
            representative.text = distinct.map { $0.text }.joined(separator: "\n")
            representative.translations = uniquePreservingOrder(simultaneous.flatMap { $0.translations })
            representative.romanization = simultaneous.compactMap { $0.romanization }.first
            representative.spans = distinct.count == 1 ? representative.spans : []
            result.append(representative)
        }
        return result
    }

    static func mergeAuxiliaryLyrics(primary: [LyricTimelineLine], auxiliary: [LyricTimelineLine], toleranceMs: Int64 = LYRIC_AUXILIARY_ALIGNMENT_TOLERANCE_MS) -> [Int64: [String]] {
        if primary.isEmpty || auxiliary.isEmpty { return [:] }
        var merged: [Int64: [String]] = [:]
        for auxiliaryLine in auxiliary.sorted(by: { $0.startTimeMs < $1.startTimeMs }) {
            let target = primary.min { lhs, rhs in
                let dl = abs(lhs.startTimeMs - auxiliaryLine.startTimeMs)
                let dr = abs(rhs.startTimeMs - auxiliaryLine.startTimeMs)
                if dl != dr { return dl < dr }
                return lhs.startTimeMs < rhs.startTimeMs
            }
            guard let target = target, abs(target.startTimeMs - auxiliaryLine.startTimeMs) <= toleranceMs, !auxiliaryLine.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
            merged[target.startTimeMs, default: []].append(auxiliaryLine.text)
        }
        return merged.mapValues { uniquePreservingOrder($0) }
    }

    static func resolveActiveLyricIndex(document: LyricDocument, positionMs: Int64) -> Int {
        if document.lines.isEmpty { return -1 }
        let adjustedPosition = positionMs - document.offsetMs
        var low = 0
        var high = document.lines.count - 1
        var candidate = -1
        while low <= high {
            let middle = (low + high) / 2
            if document.lines[middle].startTimeMs <= adjustedPosition {
                candidate = middle
                low = middle + 1
            } else {
                high = middle - 1
            }
        }
        if candidate >= 0 {
            for index in stride(from: candidate, through: 0, by: -1) {
                let line = document.lines[index]
                if adjustedPosition >= line.startTimeMs && adjustedPosition < line.endTimeMs { return index }
            }
        }
        return -1
    }

    static func resolveLyricFocusScrollOffsetPx(viewportHeightPx: Int, focusFraction: Float = 0.30) -> Int {
        if viewportHeightPx <= 0 { return 0 }
        let fraction = min(max(focusFraction, 0), 1)
        return -Int(Float(viewportHeightPx) * fraction)
    }
}