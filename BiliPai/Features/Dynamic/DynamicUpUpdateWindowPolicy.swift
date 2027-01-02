import Foundation

/// 上游 dynamic/DynamicUpUpdateWindowPolicy.kt 的 Swift 对照：关注 UP 更新时间窗（今天/24 小时/3 天/7 天/自定义）与更新摘要统计。
let DYNAMIC_UPDATE_WINDOW_DEFAULT_BATCH_PAGES = 6

enum DynamicUpUpdateWindowPreset: String, CaseIterable, Equatable {
    case today = "TODAY"
    case last24Hours = "LAST_24_HOURS"
    case last3Days = "LAST_3_DAYS"
    case last7Days = "LAST_7_DAYS"
    case custom = "CUSTOM"

    var label: String {
        switch self {
        case .today: return "今天"
        case .last24Hours: return "近 24 小时"
        case .last3Days: return "近 3 天"
        case .last7Days: return "近 7 天"
        case .custom: return "自定义"
        }
    }
}

enum DynamicUpUpdateContentScope: String, Equatable {
    case all = "ALL"
    case video = "VIDEO"

    var label: String { self == .all ? "全部动态" : "仅视频投稿" }
    var requestType: String { self == .all ? "all" : "video" }
}

enum DynamicUpUpdateStatusTab: String, Equatable {
    case updated = "UPDATED"
    case notUpdated = "NOT_UPDATED"

    var label: String { self == .updated ? "已更新" : "未更新" }
}

struct DynamicUpUpdateWindowRange: Equatable {
    var startSec: Int64
    var endSec: Int64

    var normalizedStartSec: Int64 { min(startSec, endSec) }
    var normalizedEndSec: Int64 { max(startSec, endSec) }
}

struct DynamicUpUpdateWindowEntry: Equatable {
    var uid: Int64
    var name: String
    var face: String
    var isLive: Bool = false
    var isPinned: Bool = false
    var hasUnreadDot: Bool = false
    var updatedInWindow: Bool = false
    var updateCount: Int = 0
    var videoUpdateCount: Int = 0
    var latestUpdateTs: Int64 = 0
    var latestUpdatePreview: String = ""
    var latestUpdateIsVideo: Bool = false
    var lastKnownActiveTs: Int64 = 0
}

struct DynamicUpUpdateWindowSummary: Equatable {
    var updatedEntries: [DynamicUpUpdateWindowEntry] = []
    var notUpdatedEntries: [DynamicUpUpdateWindowEntry] = []
    var oldestLoadedTs: Int64 = 0
    var coversWindowStart: Bool = false
    var totalTrackedUps: Int = 0
}

struct DynamicTimelineWindowScanState: Equatable {
    var isScanning: Bool = false
    var requestType: String = "all"
    var pagesScanned: Int = 0
    var maxPages: Int = DYNAMIC_UPDATE_WINDOW_DEFAULT_BATCH_PAGES
    var error: String? = nil
}

func resolvePresetUpdateWindowRange(preset: DynamicUpUpdateWindowPreset, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), timeZone: TimeZone = .current, customRange: DynamicUpUpdateWindowRange? = nil) -> DynamicUpUpdateWindowRange {
    let nowSec = max(nowMs / 1000, 0)
    switch preset {
    case .today:
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let startOfDay = calendar.startOfDay(for: Date(timeIntervalSince1970: Double(nowMs) / 1000))
        return DynamicUpUpdateWindowRange(startSec: max(Int64(startOfDay.timeIntervalSince1970), 0), endSec: nowSec)
    case .last24Hours:
        return DynamicUpUpdateWindowRange(startSec: max(nowSec - 24 * 3600, 0), endSec: nowSec)
    case .last3Days:
        return DynamicUpUpdateWindowRange(startSec: max(nowSec - 3 * 24 * 3600, 0), endSec: nowSec)
    case .last7Days:
        return DynamicUpUpdateWindowRange(startSec: max(nowSec - 7 * 24 * 3600, 0), endSec: nowSec)
    case .custom:
        let raw = customRange ?? DynamicUpUpdateWindowRange(startSec: max(nowSec - 24 * 3600, 0), endSec: nowSec)
        return DynamicUpUpdateWindowRange(startSec: raw.normalizedStartSec, endSec: raw.normalizedEndSec)
    }
}

struct DynamicUpdateTimelineItem: Equatable {
    var type: String = ""
    var authorMid: Int64 = 0
    var authorName: String = ""
    var authorFace: String = ""
    var pubTs: Int64 = 0
    var isVideo: Bool = false
    var isRealUser: Bool = true
    var previewCandidates: [String] = []
}

struct DynamicUpdateFollowedUser: Equatable {
    var uid: Int64
    var name: String = ""
    var face: String = ""
    var isLive: Bool = false
    var isPinned: Bool = false
    var lastActiveTs: Int64 = 0
}

func resolveOldestTimelineTimestampSec(_ items: [DynamicUpdateTimelineItem]) -> Int64 {
    var oldest = Int64.max
    for item in items where item.pubTs > 0 && item.pubTs < oldest { oldest = item.pubTs }
    return oldest == Int64.max ? 0 : oldest
}

func isDynamicItemVideoUpdate(_ item: DynamicUpdateTimelineItem) -> Bool {
    item.type == "DYNAMIC_TYPE_AV" || item.isVideo
}

func extractDynamicUpdatePreview(_ item: DynamicUpdateTimelineItem) -> String {
    let candidate = item.previewCandidates.first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ?? ""
    return candidate.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\r", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
}

private struct UpUpdateAccumulator {
    var uid: Int64
    var name: String
    var face: String
    var updateCount: Int = 0
    var videoUpdateCount: Int = 0
    var latestUpdateTs: Int64 = 0
    var latestUpdatePreview: String = ""
    var latestUpdateIsVideo: Bool = false
}

/// 单次线性遍历汇总关注 UP 在时间窗内的更新状态；不发起网络请求。
func buildDynamicUpUpdateWindowSummary(timelineItems: [DynamicUpdateTimelineItem], followedUsers: [DynamicUpdateFollowedUser], range: DynamicUpUpdateWindowRange, contentScope: DynamicUpUpdateContentScope, hasMoreTimeline: Bool, selectedGroupMemberMids: Set<Int64>? = nil, uplistUpdateMids: Set<Int64> = [], query: String = "") -> DynamicUpUpdateWindowSummary {
    let startSec = range.normalizedStartSec
    let endSec = range.normalizedEndSec
    let videoOnly = contentScope == .video
    let oldestLoadedTs = resolveOldestTimelineTimestampSec(timelineItems)
    let coversWindowStart = !hasMoreTimeline || (oldestLoadedTs >= 1 && oldestLoadedTs <= startSec)
    var updatesByUid: [Int64: UpUpdateAccumulator] = [:]
    var latestKnownTsByUid: [Int64: Int64] = [:]

    for item in timelineItems {
        if !item.isRealUser { continue }
        let mid = item.authorMid
        if mid <= 0 { continue }
        if let selected = selectedGroupMemberMids, !selected.contains(mid) { continue }
        let pubTs = item.pubTs
        let isVideo = isDynamicItemVideoUpdate(item)
        if pubTs > 0 && pubTs > (latestKnownTsByUid[mid] ?? 0) { latestKnownTsByUid[mid] = pubTs }
        if videoOnly && !isVideo { continue }
        if pubTs <= 0 || pubTs < startSec || pubTs > endSec { continue }
        let preview = extractDynamicUpdatePreview(item)
        if var acc = updatesByUid[mid] {
            acc.updateCount += 1
            if isVideo { acc.videoUpdateCount += 1 }
            if pubTs > acc.latestUpdateTs {
                acc.latestUpdateTs = pubTs
                if !preview.isEmpty { acc.latestUpdatePreview = preview }
                acc.latestUpdateIsVideo = isVideo
            } else if acc.latestUpdatePreview.isEmpty && !preview.isEmpty {
                acc.latestUpdatePreview = preview
            }
            if acc.name.isEmpty && !item.authorName.isEmpty { acc.name = item.authorName }
            if acc.face.isEmpty && !item.authorFace.isEmpty { acc.face = item.authorFace }
            updatesByUid[mid] = acc
        } else {
            updatesByUid[mid] = UpUpdateAccumulator(uid: mid, name: item.authorName, face: item.authorFace, updateCount: 1, videoUpdateCount: isVideo ? 1 : 0, latestUpdateTs: pubTs, latestUpdatePreview: preview, latestUpdateIsVideo: isVideo)
        }
    }

    let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
    var seenUids = Set<Int64>()
    var updated: [DynamicUpUpdateWindowEntry] = []
    var notUpdated: [DynamicUpUpdateWindowEntry] = []

    for user in followedUsers {
        let mid = user.uid
        guard mid > 0, seenUids.insert(mid).inserted else { continue }
        if let selected = selectedGroupMemberMids, !selected.contains(mid) { continue }
        let acc = updatesByUid[mid]
        let displayName = user.name.isEmpty ? (acc?.name ?? "") : user.name
        if !normalizedQuery.isEmpty && !displayName.localizedCaseInsensitiveContains(normalizedQuery) { continue }
        let knownTs = max(user.lastActiveTs, latestKnownTsByUid[mid] ?? 0)
        if let acc = acc {
            updated.append(DynamicUpUpdateWindowEntry(uid: mid, name: displayName, face: user.face.isEmpty ? acc.face : user.face, isLive: user.isLive, isPinned: user.isPinned, hasUnreadDot: uplistUpdateMids.contains(mid), updatedInWindow: true, updateCount: acc.updateCount, videoUpdateCount: acc.videoUpdateCount, latestUpdateTs: acc.latestUpdateTs, latestUpdatePreview: acc.latestUpdatePreview, latestUpdateIsVideo: acc.latestUpdateIsVideo, lastKnownActiveTs: knownTs))
        } else {
            notUpdated.append(DynamicUpUpdateWindowEntry(uid: mid, name: displayName, face: user.face, isLive: user.isLive, isPinned: user.isPinned, hasUnreadDot: uplistUpdateMids.contains(mid), updatedInWindow: false, lastKnownActiveTs: knownTs))
        }
    }

    // 关注列表仍在分批补齐时，把时间段内已在动态流中出现的真实 UP 也纳入已更新列表，避免漏项。
    for (mid, acc) in updatesByUid {
        guard seenUids.insert(mid).inserted else { continue }
        if !normalizedQuery.isEmpty && !acc.name.localizedCaseInsensitiveContains(normalizedQuery) { continue }
        updated.append(DynamicUpUpdateWindowEntry(uid: mid, name: acc.name, face: acc.face, hasUnreadDot: uplistUpdateMids.contains(mid), updatedInWindow: true, updateCount: acc.updateCount, videoUpdateCount: acc.videoUpdateCount, latestUpdateTs: acc.latestUpdateTs, latestUpdatePreview: acc.latestUpdatePreview, latestUpdateIsVideo: acc.latestUpdateIsVideo, lastKnownActiveTs: acc.latestUpdateTs))
    }

    updated.sort { a, b in
        if a.latestUpdateTs != b.latestUpdateTs { return a.latestUpdateTs > b.latestUpdateTs }
        if a.updateCount != b.updateCount { return a.updateCount > b.updateCount }
        return a.uid < b.uid
    }
    notUpdated.sort { a, b in
        if a.isPinned != b.isPinned { return a.isPinned && !b.isPinned }
        if a.lastKnownActiveTs != b.lastKnownActiveTs { return a.lastKnownActiveTs > b.lastKnownActiveTs }
        let nameA = a.name.lowercased(), nameB = b.name.lowercased()
        if nameA != nameB { return nameA < nameB }
        return a.uid < b.uid
    }

    return DynamicUpUpdateWindowSummary(updatedEntries: updated, notUpdatedEntries: notUpdated, oldestLoadedTs: oldestLoadedTs, coversWindowStart: coversWindowStart, totalTrackedUps: updated.count + notUpdated.count)
}

func formatUpdateWindowTimestamp(timestampSec: Int64, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), timeZone: TimeZone = .current) -> String {
    if timestampSec <= 0 { return "" }
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    let now = Date(timeIntervalSince1970: Double(nowMs) / 1000)
    let target = Date(timeIntervalSince1970: Double(timestampSec))
    let nowYear = calendar.component(.year, from: now)
    let nowDay = calendar.ordinality(of: .day, in: .year, for: now) ?? 0
    let targetYear = calendar.component(.year, from: target)
    let targetDay = calendar.ordinality(of: .day, in: .year, for: target) ?? 0
    let hour = calendar.component(.hour, from: target)
    let minute = calendar.component(.minute, from: target)
    let month = calendar.component(.month, from: target)
    let day = calendar.component(.day, from: target)
    if targetYear == nowYear && targetDay == nowDay { return String(format: "今天 %02d:%02d", hour, minute) }
    let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
    if targetYear == calendar.component(.year, from: yesterday) && targetDay == calendar.ordinality(of: .day, in: .year, for: yesterday) {
        return String(format: "昨天 %02d:%02d", hour, minute)
    }
    if targetYear == nowYear { return String(format: "%02d-%02d %02d:%02d", month, day, hour, minute) }
    return String(format: "%04d-%02d-%02d %02d:%02d", targetYear, month, day, hour, minute)
}