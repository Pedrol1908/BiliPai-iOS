import Foundation

/// 上游 LyricsMatchingPolicy.kt 的 Swift 对照：歌词候选标题/歌手/时长评分、版本一致性、自动采用门槛、排序与文本相似度（LCS + 二元组 Dice）。
let LYRIC_MATCH_MINIMUM_SCORE = 0.72
let LYRIC_MATCH_DURATION_TOLERANCE_MS: Int64 = 8_000
private let LYRIC_MATCH_STRONG_METADATA_DURATION_TOLERANCE_MS: Int64 = 30_000

enum LyricSource: String, Codable, Equatable, CaseIterable { case bilibili = "BILIBILI", local = "LOCAL", netease = "NETEASE", qqMusic = "QQ_MUSIC", kugou = "KUGOU", manual = "MANUAL" }

struct LyricQuery: Equatable {
    let title: String
    let artist: String
    let durationMs: Int64
    let originalTitle: String
    let artistIsUploader: Bool
    init(title: String, artist: String, durationMs: Int64, originalTitle: String? = nil, artistIsUploader: Bool = false) {
        self.title = title; self.artist = artist; self.durationMs = durationMs; self.originalTitle = originalTitle ?? title; self.artistIsUploader = artistIsUploader
    }
}

struct LyricCandidate: Equatable {
    let source: LyricSource
    let remoteId: String
    let title: String
    let artist: String
    let durationMs: Int64
}

private struct LyricCandidateMatch { let candidate: LyricCandidate; let titleScore: Double; let artistScore: Double; let durationScore: Double; let score: Double }

private let lyricVersionPatterns: [NSRegularExpression] = [
    try! NSRegularExpression(pattern: "\\blive\\b|现场|演唱会|舞台版", options: [.caseInsensitive]),
    try! NSRegularExpression(pattern: "\\bcover\\b|翻唱|翻自", options: [.caseInsensitive]),
    try! NSRegularExpression(pattern: "\\bremix\\b|混音", options: [.caseInsensitive]),
    try! NSRegularExpression(pattern: "\\binstrumental\\b|\\bkaraoke\\b|伴奏|纯音乐", options: [.caseInsensitive]),
    try! NSRegularExpression(pattern: "\\bsped\\s*up\\b|加速版|升速版", options: [.caseInsensitive]),
    try! NSRegularExpression(pattern: "\\bslowed\\b|降速版|慢速版", options: [.caseInsensitive]),
]

private let lyricVideoNoisePattern = "(?i)(?:\\b(?:4k|8k|\\d{3,4}p|hdr|official|music video|lyric video|video|audio|lyrics?|mv|live|cover|remix|karaoke|instrumental|piano|flac|hi-res)\\b|官方|现场版|完整版|高音质|歌词版|片段|舞台版|纯音乐|伴奏版|伴奏|卡拉ok|独奏|翻唱|自存|无损|重制版|翻自)"

func scoreLyricCandidate(query: LyricQuery, candidate: LyricCandidate) -> Double {
    matchLyricCandidate(query: query, candidate: candidate).score
}

func rankLyricCandidates(query: LyricQuery, candidates: [LyricCandidate], durationToleranceMs: Int64 = LYRIC_MATCH_DURATION_TOLERANCE_MS) -> [LyricCandidate] {
    let matches = candidates.map { matchLyricCandidate(query: query, candidate: $0) }.filter { match in
        isDurationAllowed(query: query, candidate: match.candidate, titleScore: match.titleScore, artistScore: match.artistScore, durationToleranceMs: durationToleranceMs)
    }
    return matches.sorted { lhs, rhs in
        if lhs.score != rhs.score { return lhs.score > rhs.score }
        let lp = providerPriority(lhs.candidate.source), rp = providerPriority(rhs.candidate.source)
        if lp != rp { return lp < rp }
        let ld = (query.durationMs > 0 && lhs.candidate.durationMs > 0) ? abs(query.durationMs - lhs.candidate.durationMs) : Int64.max
        let rd = (query.durationMs > 0 && rhs.candidate.durationMs > 0) ? abs(query.durationMs - rhs.candidate.durationMs) : Int64.max
        return ld < rd
    }.map { $0.candidate }
}

func selectBestLyricCandidate(query: LyricQuery, candidates: [LyricCandidate], minimumScore: Double = LYRIC_MATCH_MINIMUM_SCORE, durationToleranceMs: Int64 = LYRIC_MATCH_DURATION_TOLERANCE_MS) -> LyricCandidate? {
    rankLyricCandidates(query: query, candidates: candidates, durationToleranceMs: durationToleranceMs).first {
        isAutomaticLyricCandidateAllowed(query: query, candidate: $0, minimumScore: minimumScore, durationToleranceMs: durationToleranceMs)
    }
}

func isAutomaticLyricCandidateAllowed(query: LyricQuery, candidate: LyricCandidate, minimumScore: Double = LYRIC_MATCH_MINIMUM_SCORE, durationToleranceMs: Int64 = LYRIC_MATCH_DURATION_TOLERANCE_MS) -> Bool {
    if !lyricVersionsMatch(query.originalTitle, candidate.title) { return false }
    if query.durationMs > 0 && candidate.durationMs > 0 && abs(query.durationMs - candidate.durationMs) > durationToleranceMs { return false }
    let match = matchLyricCandidate(query: query, candidate: candidate)
    if match.score < minimumScore || match.titleScore < 0.72 { return false }
    let performerKnown = (!query.artistIsUploader && !query.artist.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) || !extractPerformerVariants(query.originalTitle).isEmpty
    if performerKnown { return match.artistScore >= 0.50 }
    return match.titleScore >= 0.90 && query.durationMs > 0 && candidate.durationMs > 0 && abs(query.durationMs - candidate.durationMs) <= durationToleranceMs
}

func lyricVersionsMatch(_ left: String, _ right: String) -> Bool {
    func versions(_ value: String) -> Set<Int> {
        var result = Set<Int>()
        let ns = value as NSString
        for (index, pattern) in lyricVersionPatterns.enumerated() where pattern.firstMatch(in: value, range: NSRange(location: 0, length: ns.length)) != nil { result.insert(index) }
        return result
    }
    return versions(left) == versions(right)
}

func lyricLinesMatch(_ left: String, _ right: String) -> Bool {
    let l = normalizeLyricMatchText(left), r = normalizeLyricMatchText(right)
    return !l.isEmpty && !r.isEmpty && stringSimilarity(l, r) >= 0.50
}

private func matchLyricCandidate(query: LyricQuery, candidate: LyricCandidate) -> LyricCandidateMatch {
    let titleScore = maximumVariantSimilarity(lyricTitleMatchVariants(query.title), lyricTitleMatchVariants(candidate.title))
    var queryArtistVariants = lyricArtistMatchVariants(query.artist) + extractPerformerVariants(query.originalTitle)
    queryArtistVariants = Array(Set(queryArtistVariants.filter { !$0.isEmpty }))
    let artistScore = maximumVariantSimilarity(queryArtistVariants, lyricArtistMatchVariants(candidate.artist))
    let durationScore = lyricDurationScore(query: query, candidate: candidate, strongMetadata: titleScore >= 0.86 && artistScore >= 0.72)
    return LyricCandidateMatch(candidate: candidate, titleScore: titleScore, artistScore: artistScore, durationScore: durationScore, score: titleScore * 0.55 + artistScore * 0.25 + durationScore * 0.20)
}

private func regexMatches(_ pattern: String, in text: String, options: NSRegularExpression.Options = []) -> [[String]] {
    guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else { return [] }
    let ns = text as NSString
    return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map { match in
        (0..<match.numberOfRanges).map { idx in
            let range = match.range(at: idx)
            return range.location == NSNotFound ? "" : ns.substring(with: range)
        }
    }
}

private func lyricTitleMatchVariants(_ value: String) -> [String] {
    var quoted: [String] = []
    for pattern in ["《([^》]+)》", "「([^」]+)」", "『([^』]+)』", "[“\"]([^”\"]+)[”\"]"] {
        for match in regexMatches(pattern, in: value) where match.count > 1 {
            quoted.append(normalizeLyricMatchText(stripLyricVideoNoise(match[1]), removeBracketedPrefix: true))
        }
    }
    let cleaned = stripLyricVideoNoise(value)
    let separatorParts = splitByRegex(cleaned, pattern: "\\s+[-|｜]\\s+")
    var variants = [value, cleaned] + separatorParts
    variants = quoted + variants.map { normalizeLyricMatchText($0, removeBracketedPrefix: true) }
    var seen = Set<String>(); var result: [String] = []
    for v in variants where !v.isEmpty && seen.insert(v).inserted { result.append(v) }
    return result
}

private func splitByRegex(_ text: String, pattern: String) -> [String] {
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return [text] }
    let ns = text as NSString
    let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
    if matches.isEmpty { return [text] }
    var parts: [String] = []
    var cursor = 0
    for match in matches {
        if match.range.location > cursor { parts.append(ns.substring(with: NSRange(location: cursor, length: match.range.location - cursor))) }
        cursor = match.range.location + match.range.length
    }
    if cursor < ns.length { parts.append(ns.substring(from: cursor)) }
    return parts
}

private func lyricArtistMatchVariants(_ value: String) -> [String] {
    let cleaned = stripLyricVideoNoise(value)
    let parts = splitByRegex(cleaned, pattern: "\\s*(?:[,，、/&+·;；]|\\bfeat\\.?\\b|\\bft\\.?\\b|\\bfeaturing\\b|\\bwith\\b)\\s*")
    var variants = [value, cleaned] + parts
    variants = variants.map { normalizeLyricMatchText($0) }
    var seen = Set<String>(); var result: [String] = []
    for v in variants where !v.isEmpty && seen.insert(v).inserted { result.append(v) }
    return result
}

private func extractPerformerVariants(_ value: String) -> [String] {
    regexMatches("([\\p{L}\\p{N}·][\\p{L}\\p{N}· _-]{1,24})\\s*[《「『]", in: value).compactMap { match in
        guard match.count > 1 else { return nil }
        let normalized = normalizeLyricMatchText(match[1])
        return normalized.isEmpty ? nil : normalized
    }
}

func stripLyricVideoNoise(_ value: String) -> String {
    value.replacingOccurrences(of: lyricVideoNoisePattern, with: " ", options: [.regularExpression, .caseInsensitive])
}

private func maximumVariantSimilarity(_ leftVariants: [String], _ rightVariants: [String]) -> Double {
    var best = 0.0
    for left in leftVariants { for right in rightVariants { best = max(best, stringSimilarity(left, right)) } }
    return best
}

private func lyricDurationScore(query: LyricQuery, candidate: LyricCandidate, strongMetadata: Bool) -> Double {
    if query.durationMs <= 0 || candidate.durationMs <= 0 { return 0.5 }
    let difference = abs(query.durationMs - candidate.durationMs)
    if difference <= LYRIC_MATCH_DURATION_TOLERANCE_MS {
        return 1.0 - Double(difference) / Double(LYRIC_MATCH_DURATION_TOLERANCE_MS)
    }
    if strongMetadata && difference <= LYRIC_MATCH_STRONG_METADATA_DURATION_TOLERANCE_MS {
        return 0.35 * (1.0 - Double(difference - LYRIC_MATCH_DURATION_TOLERANCE_MS) / Double(LYRIC_MATCH_STRONG_METADATA_DURATION_TOLERANCE_MS - LYRIC_MATCH_DURATION_TOLERANCE_MS))
    }
    return 0
}

private func isDurationAllowed(query: LyricQuery, candidate: LyricCandidate, titleScore: Double, artistScore: Double, durationToleranceMs: Int64) -> Bool {
    if query.durationMs <= 0 || candidate.durationMs <= 0 { return true }
    let strongMetadata = titleScore >= 0.86 && artistScore >= 0.72
    let allowed = strongMetadata ? max(durationToleranceMs, LYRIC_MATCH_STRONG_METADATA_DURATION_TOLERANCE_MS) : durationToleranceMs
    return abs(query.durationMs - candidate.durationMs) <= allowed
}

private func providerPriority(_ source: LyricSource) -> Int {
    switch source { case .netease: return 0; case .qqMusic: return 1; case .kugou: return 2; case .bilibili: return 3; case .local: return 4; case .manual: return 5 }
}

private func normalizeLyricMatchText(_ value: String, removeBracketedPrefix: Bool = false) -> String {
    var normalized = value.precomposedStringWithCompatibilityMapping.lowercased()
    if removeBracketedPrefix {
        normalized = normalized.replacingOccurrences(of: "^(?:【[^】]*】|\\[[^]]*])+", with: "", options: .regularExpression)
    }
    return normalized.replacingOccurrences(of: "[^\\p{L}\\p{N}]", with: "", options: .regularExpression)
}

private func stringSimilarity(_ left: String, _ right: String) -> Double {
    if left == right { return 1 }
    if left.isEmpty || right.isEmpty { return 0 }
    return max(lcsSimilarity(left, right), bigramDiceSimilarity(left, right))
}

private func lcsSimilarity(_ left: String, _ right: String) -> Double {
    let l = Array(left), r = Array(right)
    if l.isEmpty || r.isEmpty { return 0 }
    var previous = Array(repeating: 0, count: r.count + 1)
    var current = Array(repeating: 0, count: r.count + 1)
    for lc in l {
        for j in 0..<r.count {
            current[j + 1] = lc == r[j] ? previous[j] + 1 : max(previous[j + 1], current[j])
        }
        previous = current
        current = Array(repeating: 0, count: r.count + 1)
    }
    return Double(previous[r.count]) / Double(max(l.count, r.count))
}

private func bigramDiceSimilarity(_ left: String, _ right: String) -> Double {
    let l = Array(left), r = Array(right)
    if l.count < 2 || r.count < 2 { return l == r ? 1 : 0 }
    func bigrams(_ chars: [Character]) -> [String: Int] {
        var counts: [String: Int] = [:]
        for i in 0..<(chars.count - 1) { let key = String(chars[i...i+1]); counts[key, default: 0] += 1 }
        return counts
    }
    let leftCounts = bigrams(l), rightCounts = bigrams(r)
    var overlap = 0
    for (key, count) in leftCounts { overlap += min(count, rightCounts[key] ?? 0) }
    let total = (l.count - 1) + (r.count - 1)
    return total == 0 ? 0 : 2.0 * Double(overlap) / Double(total)
}