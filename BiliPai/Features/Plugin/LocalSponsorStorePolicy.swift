import Foundation

/// 上游 plugin/LocalSponsorStore.kt 的纯策略部分：本地 SponsorBlock 片段指纹、UP 规则生成片头/片尾段与库容量归一化。
let LOCAL_SPONSOR_SEGMENT_LIMIT = 2000
let LOCAL_SPONSOR_UP_RULE_LIMIT = 500
let LOCAL_SPONSOR_WHITELIST_LIMIT = 500
let LOCAL_SPONSOR_SUPPRESSED_LIMIT = 1000

struct LocalSponsorSegmentSpec: Equatable {
    var segment: [Float]
    var uuid: String
    var category: String
    var actionType: String
    var locked: Int = 1
    var votes: Int = 1
    var videoDuration: Float = 0
    var source: String
    var confidence: Float = 1
    var note: String = ""
}

struct LocalSponsorSegmentRecord: Equatable {
    var id: String
    var bvid: String
    var cid: Int64 = 0
    var videoTitle: String = ""
    var upMid: Int64 = 0
    var upName: String = ""
    var startMs: Int64
    var endMs: Int64
    var category: String = "sponsor"
    var actionType: String = "skip"
    var source: String = "local_manual"
    var note: String = ""
    var createdAtMs: Int64 = 0
    var updatedAtMs: Int64 = 0
}

struct LocalSponsorUpRule: Equatable {
    var upMid: Int64
    var upName: String = ""
    var skipIntroSeconds: Float = 0
    var skipOutroSeconds: Float = 0
    var enabled: Bool = true
    var updatedAtMs: Int64 = 0
}

struct LocalSponsorWhitelistedUp: Equatable {
    var upMid: Int64
    var upName: String = ""
    var createdAtMs: Int64 = 0
}

struct SuppressedSponsorSegment: Equatable {
    var bvid: String
    var cid: Int64 = 0
    var segmentId: String = ""
    var fingerprint: String
    var createdAtMs: Int64 = 0
}

struct LocalSponsorLibrary: Equatable {
    var version: Int = 1
    var segments: [LocalSponsorSegmentRecord] = []
    var upRules: [LocalSponsorUpRule] = []
    var whitelistedUps: [LocalSponsorWhitelistedUp] = []
    var suppressed: [SuppressedSponsorSegment] = []
}

/// 片段指纹按 2 秒桶取整，用于跨来源去重/抑制匹配。
func buildLocalSegmentFingerprint(category: String, startMs: Int64, endMs: Int64) -> String {
    let startBucket = (max(startMs, 0) / 2_000) * 2
    let endBucket = (max(endMs, 0) / 2_000) * 2
    return "\(category):\(startBucket):\(endBucket)"
}

/// 由 UP 规则生成固定片头/片尾片段；视频太短（<= intro+outro+5s）或规则关闭时返回空。
func resolveUpRuleSegments(upRule: LocalSponsorUpRule, bvid: String, cid: Int64, videoDurationSeconds: Float) -> [LocalSponsorSegmentSpec] {
    if !upRule.enabled || videoDurationSeconds <= 0 { return [] }
    let intro = max(upRule.skipIntroSeconds, 0)
    let outro = max(upRule.skipOutroSeconds, 0)
    if intro == 0 && outro == 0 { return [] }
    if videoDurationSeconds <= intro + outro + 5 { return [] }
    let upLabel = upRule.upName.isEmpty ? "UP \(upRule.upMid)" : upRule.upName
    var result: [LocalSponsorSegmentSpec] = []
    if intro >= 1 {
        result.append(LocalSponsorSegmentSpec(segment: [0, intro], uuid: "local_up_intro_\(upRule.upMid)_\(bvid)_\(cid)", category: "intro", actionType: "skip", videoDuration: videoDurationSeconds, source: "local_up_rule", confidence: 0.95, note: "\(upLabel) 固定片头 (\(Int(intro))s)"))
    }
    if outro >= 1 {
        let start = max(videoDurationSeconds - outro, intro + 1)
        if videoDurationSeconds - start >= 1 {
            result.append(LocalSponsorSegmentSpec(segment: [start, videoDurationSeconds], uuid: "local_up_outro_\(upRule.upMid)_\(bvid)_\(cid)", category: "outro", actionType: "skip", videoDuration: videoDurationSeconds, source: "local_up_rule", confidence: 0.95, note: "\(upLabel) 固定片尾 (\(Int(outro))s)"))
        }
    }
    return result
}

/// 库裁剪：去重（片段按 id，UP 规则按 upMid，白名单按 upMid，抑制按指纹）并应用上限，保留最新条目。
func normalizeLocalSponsorLibrary(_ library: LocalSponsorLibrary) -> LocalSponsorLibrary {
    var result = library
    var seenSegment = Set<String>()
    result.segments = library.segments.reversed().filter { seenSegment.insert($0.id).inserted }.reversed().prefix(LOCAL_SPONSOR_SEGMENT_LIMIT).map { $0 }
    var seenRule = Set<Int64>()
    result.upRules = library.upRules.reversed().filter { seenRule.insert($0.upMid).inserted }.reversed().prefix(LOCAL_SPONSOR_UP_RULE_LIMIT).map { $0 }
    var seenWhite = Set<Int64>()
    result.whitelistedUps = library.whitelistedUps.reversed().filter { seenWhite.insert($0.upMid).inserted }.reversed().prefix(LOCAL_SPONSOR_WHITELIST_LIMIT).map { $0 }
    var seenSuppressed = Set<String>()
    result.suppressed = library.suppressed.reversed().filter { seenSuppressed.insert($0.fingerprint).inserted }.reversed().prefix(LOCAL_SPONSOR_SUPPRESSED_LIMIT).map { $0 }
    return result
}

func isSponsorSegmentSuppressed(bvid: String, cid: Int64, category: String, startMs: Int64, endMs: Int64, suppressed: [SuppressedSponsorSegment]) -> Bool {
    let fingerprint = buildLocalSegmentFingerprint(category: category, startMs: startMs, endMs: endMs)
    return suppressed.contains { entry in
        entry.fingerprint == fingerprint && (entry.bvid.isEmpty || entry.bvid == bvid) && (entry.cid <= 0 || entry.cid == cid)
    }
}