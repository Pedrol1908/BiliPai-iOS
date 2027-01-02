import Foundation

/// 上游 list/PersonalRecapPolicy.kt 的 Swift 对照：个人回顾（今日/近七天/近一个月窗口与 7/30 天毫秒偏移、RSS 以 \u001f 首段聚合最常读源、视频仅 ARCHIVE/PGC/CHEESE 且 progress=-1 全额时长否则按进度、UP 主按次数后时长排序、历史翻页每页 30 最多 10 页与游标终止条件）。
let PERSONAL_RECAP_DAY_MS: Int64 = 86_400_000
let PERSONAL_RECAP_RSS_KEY_SEPARATOR = "\u{001F}"
let PERSONAL_RECAP_HISTORY_PAGE_SIZE = 30
let PERSONAL_RECAP_HISTORY_MAX_PAGES = 10
let PERSONAL_RECAP_VIDEO_BUSINESSES: Set<String> = ["ARCHIVE", "PGC", "CHEESE"]
let PERSONAL_RECAP_UP_FALLBACK_NAME = "UP主"

enum PersonalRecapWindowSpec: String, CaseIterable {
    case today = "TODAY"
    case lastSevenDays = "LAST_SEVEN_DAYS"
    case lastMonth = "LAST_MONTH"

    var label: String {
        switch self {
        case .today: return "今日"
        case .lastSevenDays: return "近七天"
        case .lastMonth: return "近一个月"
        }
    }

    var labelResource: String {
        switch self {
        case .today: return "w13_recap_win_today"
        case .lastSevenDays: return "w13_recap_win_7d"
        case .lastMonth: return "w13_recap_win_30d"
        }
    }
}

struct PersonalRssRecapStatsSpec: Equatable {
    var readCount: Int = 0
    var topSourceKey: String? = nil
    var readTimestampsMs: [Int64] = []
}

struct PersonalUpRecapSpec: Equatable {
    let mid: Int64
    let name: String
    let face: String
    let watchCount: Int
    let totalDurationSec: Int64
}

struct PersonalVideoRecapStatsSpec: Equatable {
    var videoCount: Int = 0
    var totalDurationSec: Int64 = 0
    var finishedCount: Int = 0
    var topUps: [PersonalUpRecapSpec] = []
    var watchTimestampsMs: [Int64] = []
    var historyMayBeIncomplete: Bool = false
}

struct HistoryRecapItemSpec: Equatable {
    let viewAtSec: Int64
    let business: String
    let progress: Int64
    let durationSec: Int64
    let authorMid: Int64
    let authorName: String
    let authorFace: String
}

func resolvePersonalRecapWindowStartSpec(nowMs: Int64, window: PersonalRecapWindowSpec, startOfTodayMs: Int64) -> Int64 {
    switch window {
    case .today: return startOfTodayMs
    case .lastSevenDays: return nowMs - 7 * PERSONAL_RECAP_DAY_MS
    case .lastMonth: return nowMs - 30 * PERSONAL_RECAP_DAY_MS
    }
}

func aggregatePersonalRssRecapSpec(readTimestamps: [String: Int64], windowStartMs: Int64) -> PersonalRssRecapStatsSpec {
    let inWindow = readTimestamps.filter { $0.value >= windowStartMs }
    if inWindow.isEmpty { return PersonalRssRecapStatsSpec() }
    var counts: [String: Int] = [:]
    for key in inWindow.keys {
        let first = key.components(separatedBy: PERSONAL_RECAP_RSS_KEY_SEPARATOR).first ?? ""
        if !first.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { counts[first, default: 0] += 1 }
    }
    let topSourceKey = counts.max { a, b in a.value < b.value }?.key
    return PersonalRssRecapStatsSpec(readCount: inWindow.count, topSourceKey: topSourceKey, readTimestampsMs: Array(inWindow.values))
}

func resolvePersonalRecapItemDurationSecSpec(progress: Int64, durationSec: Int64) -> Int64 {
    let safeDuration = max(durationSec, 0)
    if progress == -1 { return safeDuration }
    return min(max(progress, 0), safeDuration)
}

func aggregatePersonalVideoRecapSpec(items: [HistoryRecapItemSpec], windowStartSec: Int64) -> PersonalVideoRecapStatsSpec {
    let inWindow = items.filter { $0.viewAtSec >= windowStartSec && PERSONAL_RECAP_VIDEO_BUSINESSES.contains($0.business) }
    if inWindow.isEmpty { return PersonalVideoRecapStatsSpec() }
    let totalDuration = inWindow.reduce(Int64(0)) { $0 + resolvePersonalRecapItemDurationSecSpec(progress: $1.progress, durationSec: $1.durationSec) }
    var groups: [Int64: [HistoryRecapItemSpec]] = [:]
    for item in inWindow where item.authorMid > 0 { groups[item.authorMid, default: []].append(item) }
    let topUps = groups.map { mid, entries -> PersonalUpRecapSpec in
        let first = entries.first
        let rawName = first?.authorName ?? ""
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? PERSONAL_RECAP_UP_FALLBACK_NAME : rawName
        let total = entries.reduce(Int64(0)) { $0 + resolvePersonalRecapItemDurationSecSpec(progress: $1.progress, durationSec: $1.durationSec) }
        return PersonalUpRecapSpec(mid: mid, name: name, face: first?.authorFace ?? "", watchCount: entries.count, totalDurationSec: total)
    }.sorted { a, b in
        if a.watchCount != b.watchCount { return a.watchCount > b.watchCount }
        return a.totalDurationSec > b.totalDurationSec
    }
    return PersonalVideoRecapStatsSpec(videoCount: inWindow.count, totalDurationSec: totalDuration, finishedCount: inWindow.filter { $0.progress == -1 }.count, topUps: topUps, watchTimestampsMs: inWindow.map { $0.viewAtSec * 1000 }, historyMayBeIncomplete: false)
}

func shouldContinuePersonalRecapHistoryPagingSpec(pageEmpty: Bool, lastViewAtSec: Int64?, windowStartMs: Int64, hasCursor: Bool, cursorMax: Int64, cursorViewAt: Int64, previousCursorMax: Int64, previousCursorViewAt: Int64) -> Bool {
    if pageEmpty { return false }
    if let last = lastViewAtSec, last * 1000 < windowStartMs { return false }
    if !hasCursor { return false }
    if cursorMax <= 0 || (cursorMax == previousCursorMax && cursorViewAt == previousCursorViewAt) { return false }
    return true
}