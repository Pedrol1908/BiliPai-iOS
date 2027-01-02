import Foundation

/// 上游 video/companion/VideoFreeAiChatController.kt 的 Swift 对照：视频伴读自由聊天（4 态回合、字幕 10000 字符上限、10 轮保留 4 条裁剪、5 分钟缓存锚点、时间戳提取去重最多 8 个与居中截取字幕窗口）。
let MAX_VIDEO_FREE_CHAT_SUBTITLE_CHARS = 10_000
let VIDEO_FREE_CHAT_HISTORY_MAX_TURNS = 10
let VIDEO_FREE_CHAT_HISTORY_TRIM_BATCH = 4
let SUBTITLE_CACHE_ANCHOR_BUCKET_MS: Int64 = 300_000
let VIDEO_FREE_CHAT_TIMESTAMP_MAX_COUNT = 8
let VIDEO_FREE_CHAT_TIMESTAMP_DURATION_TOLERANCE_SEC: Int64 = 5

enum VideoFreeChatTurnStatusSpec: String, Equatable, CaseIterable { case generating = "GENERATING", complete = "COMPLETE", stopped = "STOPPED", failed = "FAILED" }

func extractTimestampSecondsFromTextSpec(_ text: String, maxDurationSec: Int64? = nil, maxCount: Int = VIDEO_FREE_CHAT_TIMESTAMP_MAX_COUNT) -> [Int64] {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return [] }
    let pattern = "(?<!\\d)(\\d{1,2}):(\\d{2})(?::(\\d{2}))?(?!\\d)"
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
    let ns = trimmed as NSString
    var seen = Set<Int64>()
    var results: [Int64] = []
    for match in regex.matches(in: trimmed, options: [], range: NSRange(location: 0, length: ns.length)) {
        guard let g1 = Int64(ns.substring(with: match.range(at: 1))), let g2 = Int64(ns.substring(with: match.range(at: 2))) else { continue }
        let thirdRange = match.range(at: 3)
        var seconds: Int64
        if thirdRange.location != NSNotFound, let g3 = Int64(ns.substring(with: thirdRange)) {
            if g2 >= 60 || g3 >= 60 { continue }
            seconds = g1 * 3600 + g2 * 60 + g3
        } else {
            if g2 >= 60 { continue }
            seconds = g1 * 60 + g2
        }
        if let maxDuration = maxDurationSec, maxDuration > 0, seconds > maxDuration + VIDEO_FREE_CHAT_TIMESTAMP_DURATION_TOLERANCE_SEC { continue }
        if seen.insert(seconds).inserted { results.append(seconds) }
        if results.count >= maxCount { break }
    }
    return results
}

func formatVideoFreeChatSubtitlesSpec(cues: [(startMs: Int64, text: String)], positionMs: Int64, maxChars: Int = MAX_VIDEO_FREE_CHAT_SUBTITLE_CHARS) -> String {
    let cleaned: [(Int64, String)] = cues.compactMap { cue in
        let txt = cue.text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
        return txt.isEmpty ? nil : (cue.startMs, txt)
    }
    if cleaned.isEmpty { return "" }
    let full = cleaned.map { "[\($0.0 / 1000)] \($0.1)" }.joined(separator: "\n")
    if full.count <= maxChars { return full }
    var pivot = cleaned.firstIndex(where: { $0.0 >= positionMs }) ?? (cleaned.count - 1)
    var left = pivot
    var right = pivot
    func line(_ i: Int) -> String { "[\(cleaned[i].0 / 1000)] \(cleaned[i].1)" }
    var selected = [line(pivot)]
    var total = selected[0].count + 1
    while left > 0 || right < cleaned.count - 1 {
        var added = false
        if left > 0 {
            let cand = line(left - 1)
            if total + cand.count + 1 <= maxChars { left -= 1; selected.insert(cand, at: 0); total += cand.count + 1; added = true }
        }
        if right < cleaned.count - 1 {
            let cand = line(right + 1)
            if total + cand.count + 1 <= maxChars { right += 1; selected.append(cand); total += cand.count + 1; added = true }
        }
        if !added { break }
    }
    let prefix = left > 0 ? "（以下为当前播放位置附近的字幕节选）\n" : ""
    return prefix + selected.joined(separator: "\n")
}

func resolveVideoFreeChatPinnedSkillIdSpec(pinnedSkillId: String?, skillIds: [String], enabledSkillIds: Set<String>) -> String? {
    guard let id = pinnedSkillId, skillIds.contains(id), enabledSkillIds.contains(id) else { return nil }
    return id
}