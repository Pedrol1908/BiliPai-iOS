import Foundation

/// 上游 plugin/SponsorBlockPlugin.kt 的 Swift 对照：空降助手（片段规范化/锁定与票数排序去重、进度标记按模式过滤、社区+本地片段优先级合并与 4s POI/3s·40% 重叠仲裁、跳过后回看重置、配置默认值与规范化、模式标签）。
let SPONSORBLOCK_DEFAULT_DAILY_SUMMARY_PREFIX = "今日空降助手已帮你节省"
let SPONSORBLOCK_MAX_FALLBACK_SERVERS = 8

struct SponsorSegmentSpec: Equatable {
    let uuid: String
    let category: String
    let actionType: String
    let startTimeMs: Int64
    let endTimeMs: Int64
    let locked: Bool
    let votes: Int
    let confidence: Float
    let source: String
    let note: String?
    let remoteServerBaseUrl: String?
    let isMarkerOnlyType: Bool
    var duration: Int64 { endTimeMs - startTimeMs }
}

struct SponsorProgressMarkerSpec: Equatable {
    let segmentId: String
    let category: String
    let startTimeMs: Int64
    let endTimeMs: Int64
    let colorHex: String?
    let source: String
    let note: String?
    let actionType: String
    let remoteServerBaseUrl: String?
}

struct SponsorBlockAboutItemSpec: Equatable {
    let title: String
    let subtitle: String?
    let value: String?
}

struct SponsorBlockConfigSpec: Equatable {
    var autoSkip: Bool = true
    var markerModeRaw: String = "SPONSOR_ONLY"
    var skipSponsor: Bool = true
    var skipIntro: Bool = true
    var skipOutro: Bool = true
    var skipInteraction: Bool = true
    var categoryBehaviorRaw: [String: String] = [:]
    var categoryColorHex: [String: String] = [:]
    var minimumSegmentDurationSeconds: Float = 0
    var skipToastEnabled: Bool = true
    var skipUndoBannerEnabled: Bool = false
    var feedBadgeEnabled: Bool = true
    var dataSourceModeRaw: String = ""
    var localAutoDetectEnabled: Bool = true
    var localDetectChaptersEnabled: Bool = true
    var localDetectAiSummaryEnabled: Bool = true
    var localDetectCommentsEnabled: Bool = true
    var localDetectSubtitlesEnabled: Bool = true
    var localDetectDanmakuEnabled: Bool = true
    var localLowConfidenceManualOnly: Bool = true
    var serverBaseUrl: String = ""
    var fallbackServerBaseUrls: [String] = []
    var userId: String = ""
    var communityTrackingEnabled: Bool = false
    var communityContributionEnabled: Bool = false
    var dailySummaryNotificationEnabled: Bool = false
    var dailySummaryNotificationPrefix: String = SPONSORBLOCK_DEFAULT_DAILY_SUMMARY_PREFIX
}

func normalizeSponsorSegmentsSpec(_ segments: [SponsorSegmentSpec]) -> [SponsorSegmentSpec] {
    let valid = segments.filter { seg in
        if seg.startTimeMs < 0 { return false }
        if seg.endTimeMs > seg.startTimeMs { return true }
        if seg.actionType == "POI" && seg.endTimeMs == seg.startTimeMs { return true }
        if seg.actionType == "FULL" && seg.startTimeMs == 0 && seg.endTimeMs == 0 { return true }
        return false
    }
    let byRank = valid.sorted { a, b in
        if a.locked != b.locked { return a.locked && !b.locked }
        return a.votes > b.votes
    }
    var seenSpan = Set<String>()
    var uniqueSpan: [SponsorSegmentSpec] = []
    for seg in byRank {
        let key = "\(seg.category)|\(seg.actionType)|\(seg.startTimeMs)|\(seg.endTimeMs)"
        if seenSpan.insert(key).inserted { uniqueSpan.append(seg) }
    }
    var seenUuid = Set<String>()
    var uniqueUuid: [SponsorSegmentSpec] = []
    for seg in uniqueSpan {
        if seenUuid.insert(seg.uuid).inserted { uniqueUuid.append(seg) }
    }
    return uniqueUuid.sorted { a, b in
        if a.startTimeMs != b.startTimeMs { return a.startTimeMs < b.startTimeMs }
        return a.endTimeMs < b.endTimeMs
    }
}

func resolveSponsorProgressMarkersSpec(_ segments: [SponsorSegmentSpec], markerMode: String, categoryColors: [String: String] = [:], includeWholeVideo: Bool = false) -> [SponsorProgressMarkerSpec] {
    if markerMode == "OFF" { return [] }
    return segments.filter { seg in
        if markerMode == "SPONSOR_ONLY" { return seg.category == "SPONSOR" }
        return true
    }.filter { includeWholeVideo || $0.actionType != "FULL" }.map { seg in
        SponsorProgressMarkerSpec(segmentId: seg.uuid, category: seg.category, startTimeMs: seg.startTimeMs, endTimeMs: seg.endTimeMs, colorHex: categoryColors[seg.category], source: seg.source, note: seg.note, actionType: seg.actionType, remoteServerBaseUrl: seg.remoteServerBaseUrl)
    }
}

func sponsorSegmentSourcePrioritySpec(_ source: String) -> Int {
    switch source {
    case "LOCAL_MANUAL", "LOCAL_CONFIRMED": return 100
    case "LOCAL_UP_RULE": return 90
    case "REMOTE", "LOCAL_COMMUNITY_BACKUP": return 80
    case "LOCAL_CHAPTER": return 70
    case "LOCAL_AI_SUMMARY": return 60
    case "LOCAL_COMMENT": return 55
    case "LOCAL_DANMAKU": return 50
    case "LOCAL_SUBTITLE": return 45
    default: return 40
    }
}

func resolvePlaybackSponsorSegmentsSpec(remoteSegments: [SponsorSegmentSpec], localSegments: [SponsorSegmentSpec], behaviorFor: (String) -> String, minimumSegmentDurationSeconds: Float) -> [SponsorSegmentSpec] {
    func isEligible(_ seg: SponsorSegmentSpec) -> Bool { behaviorFor(seg.category) != "DISABLED" }
    let normalizedRemote = normalizeSponsorSegmentsSpec(remoteSegments.filter(isEligible))
    let validLocal = localSegments.filter(isEligible).filter { seg in
        seg.endTimeMs > seg.startTimeMs || (seg.actionType == "FULL" && seg.startTimeMs == 0 && seg.endTimeMs == 0) || seg.actionType == "POI"
    }
    if normalizedRemote.isEmpty && validLocal.isEmpty { return [] }
    let sortedCandidates = validLocal.sorted { a, b in
        let aMeets = a.isMarkerOnlyType || Float(a.duration) >= minimumSegmentDurationSeconds
        let bMeets = b.isMarkerOnlyType || Float(b.duration) >= minimumSegmentDurationSeconds
        if aMeets != bMeets { return aMeets && !bMeets }
        let pa = sponsorSegmentSourcePrioritySpec(a.source)
        let pb = sponsorSegmentSourcePrioritySpec(b.source)
        if pa != pb { return pa > pb }
        if a.locked != b.locked { return a.locked && !b.locked }
        if a.confidence != b.confidence { return a.confidence > b.confidence }
        if a.votes != b.votes { return a.votes > b.votes }
        return a.startTimeMs < b.startTimeMs
    }
    var accepted = normalizedRemote
    for candidate in sortedCandidates {
        if candidate.actionType == "POI" {
            let duplicatePoi = accepted.contains { existing in
                existing.actionType == "POI" && abs(existing.startTimeMs - candidate.startTimeMs) <= 4_000
            }
            if !duplicatePoi { accepted.append(candidate) }
            continue
        }
        if candidate.actionType == "FULL" && candidate.startTimeMs == 0 && candidate.endTimeMs == 0 {
            let exists = accepted.contains { $0.actionType == "FULL" && $0.category == candidate.category }
            if !exists { accepted.append(candidate) }
            continue
        }
        let overlapsAccepted = accepted.contains { existing in
            if existing.actionType == "POI" { return false }
            if existing.actionType == "FULL" && existing.startTimeMs == 0 && existing.endTimeMs == 0 { return false }
            let overlapStart = max(existing.startTimeMs, candidate.startTimeMs)
            let overlapEnd = min(existing.endTimeMs, candidate.endTimeMs)
            let overlapMs = overlapEnd - overlapStart
            if overlapMs <= 0 { return false }
            let lenA = existing.endTimeMs - existing.startTimeMs
            let lenB = candidate.endTimeMs - candidate.startTimeMs
            let minLen = min(lenA, lenB)
            if overlapMs >= 3_000 { return true }
            if minLen > 0 && Float(overlapMs) / Float(minLen) >= 0.4 { return true }
            return false
        }
        if !overlapsAccepted { accepted.append(candidate) }
    }
    return accepted.sorted { a, b in
        if a.startTimeMs != b.startTimeMs { return a.startTimeMs < b.startTimeMs }
        return a.endTimeMs < b.endTimeMs
    }
}

func resetSkippedSegmentsForSeekSpec(segments: [SponsorSegmentSpec], skippedIds: Set<String>, seekPositionMs: Int64) -> Set<String> {
    var result = Set<String>()
    for skippedId in skippedIds {
        guard let segment = segments.first(where: { $0.uuid == skippedId }) else {
            result.insert(skippedId)
            continue
        }
        if seekPositionMs > segment.endTimeMs { result.insert(skippedId) }
    }
    return result
}

func resolveSponsorBlockAboutItemModelSpec() -> SponsorBlockAboutItemSpec {
    SponsorBlockAboutItemSpec(title: "关于空降助手", subtitle: "BiliFlashDrop", value: nil)
}

func resolveSponsorBlockMarkerModeLabelSpec(_ mode: String) -> String {
    switch mode {
    case "OFF": return "关闭"
    case "SPONSOR_ONLY": return "仅恰饭"
    case "ALL_SKIPPABLE": return "全部可跳过"
    default: return "仅恰饭"
    }
}

func normalizeSponsorBlockCategoryBehaviorsSpec(_ raw: [String: String], allowedBehaviors: [String]) -> [String: String] {
    var out: [String: String] = [:]
    for (category, value) in raw {
        out[category] = allowedBehaviors.contains(value) ? value : "MANUAL"
    }
    return out
}

func normalizeSponsorBlockColorMapSpec(_ raw: [String: String], allowedCategories: [String]) -> [String: String] {
    var out: [String: String] = [:]
    for (category, color) in raw where allowedCategories.contains(category) {
        if color.range(of: "^#[0-9a-fA-F]{6}$", options: .regularExpression) != nil {
            out[category] = color.uppercased()
        }
    }
    return out
}

func normalizeSponsorBlockFallbackServersSpec(_ raw: [String], primary: String, maxCount: Int = SPONSORBLOCK_MAX_FALLBACK_SERVERS) -> [String] {
    var seen = Set<String>([primary])
    var out: [String] = []
    for item in raw {
        let trimmed = item.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { continue }
        if seen.insert(trimmed).inserted { out.append(trimmed) }
        if out.count >= maxCount { break }
    }
    return out
}

func normalizeSponsorBlockMinimumDurationSpec(_ value: Float) -> Float {
    max(value, 0)
}