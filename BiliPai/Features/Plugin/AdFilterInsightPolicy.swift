import Foundation

/// 上游 plugin/AdFilterInsightPolicy.kt 的 Swift 对照：广告过滤洞察策略（历史存储名 filter_history、UP 档案存储名 up_profiles；历史上限 120、UP 档案上限 160；过滤原因六类 BLOCKED_UP/SPONSORED/CLICKBAIT/CUSTOM_KEYWORD/TAG_KEYWORD/LOW_VIEW 及本地化标签 UP 拉黑/广告推广/标题党/关键词/视频标签/低播放量；过滤记录含原因类型/原因标签/命中文本/视频标题/bvid/cid/封面/UP 名/UP 头像/UP mid/播放量/时间戳；洞察摘要含过滤总数、拉黑 UP 数、广告/标题党/低播放量/自定义关键词各前 N 条、已知 UP 档案与拉黑 UP 档案；摘要按时间倒序，最近条数下限 1，自定义关键词合并 CUSTOM_KEYWORD 与 TAG_KEYWORD；拉黑 UP 档案按名忽略大小写匹配 BLOCKED_UP 记录，头像取最新非空记录或缓存档案，mid 取正数记录或缓存，计数为匹配条数；已知 UP 档案由记录生成（名字非空且头像非空或 mid>0）并与缓存合并去重；记录头像为空时按 mid 优先、名忽略大小写回退缓存档案；存储读写失败回退空列表，写锁串行，追加时按 原因:bvid:cid:标题:upMid 去重、倒序并截断 120，同时 upsert UP 档案；档案合并取较新 updatedAt 并补全空字段，上限 160）。
let AD_FILTER_INSIGHT_SPEC_HISTORY_STORE_NAME = "filter_history"
let AD_FILTER_INSIGHT_SPEC_UP_PROFILE_STORE_NAME = "up_profiles"
let AD_FILTER_INSIGHT_SPEC_HISTORY_LIMIT = 120
let AD_FILTER_INSIGHT_SPEC_UP_PROFILE_LIMIT = 160

enum AdFilterInsightSpecReasonType: String, CaseIterable {
    case blockedUp = "BLOCKED_UP"
    case sponsored = "SPONSORED"
    case clickbait = "CLICKBAIT"
    case customKeyword = "CUSTOM_KEYWORD"
    case tagKeyword = "TAG_KEYWORD"
    case lowView = "LOW_VIEW"
}

struct AdFilterInsightSpecRecord: Equatable {
    let reasonType: AdFilterInsightSpecReasonType
    let reasonLabel: String
    let matchedText: String
    let videoTitle: String
    let bvid: String
    let cid: Int64
    let videoCoverUrl: String
    let upName: String
    let upFaceUrl: String
    let upMid: Int64
    let viewCount: Int
    let timestampMs: Int64
}

struct AdFilterInsightSpecUpProfile: Equatable {
    let name: String
    let faceUrl: String
    let mid: Int64
    let updatedAtMs: Int64
}

struct AdFilterInsightSpecBlockedUpProfile: Equatable {
    let name: String
    let faceUrl: String
    let mid: Int64
    let filteredCount: Int
}

struct AdFilterInsightSpecSummary: Equatable {
    let totalFilteredCount: Int
    let blockedUpCount: Int
    let sponsoredRecords: [AdFilterInsightSpecRecord]
    let clickbaitRecords: [AdFilterInsightSpecRecord]
    let lowViewRecords: [AdFilterInsightSpecRecord]
    let customKeywordRecords: [AdFilterInsightSpecRecord]
    let upProfiles: [AdFilterInsightSpecUpProfile]
    let blockedUpProfiles: [AdFilterInsightSpecBlockedUpProfile]
}

func resolveAdFilterInsightSpecReasonLabel(_ reasonType: AdFilterInsightSpecReasonType) -> (key: String, fallback: String) {
    switch reasonType {
    case .blockedUp: return ("w15_ad_reason_blocked_up", "UP 拉黑")
    case .sponsored: return ("w15_ad_reason_sponsored", "广告推广")
    case .clickbait: return ("w15_ad_reason_clickbait", "标题党")
    case .customKeyword: return ("w15_ad_reason_keyword", "关键词")
    case .tagKeyword: return ("w15_ad_reason_tag", "视频标签")
    case .lowView: return ("w15_ad_reason_low_view", "低播放量")
    }
}

func resolveAdFilterInsightSpecBlockedUpProfiles(records: [AdFilterInsightSpecRecord], blockedUpNames: [String], cachedUpProfiles: [AdFilterInsightSpecUpProfile] = []) -> [AdFilterInsightSpecBlockedUpProfile] {
    blockedUpNames.map { name in
        let matched = records.filter { $0.reasonType == .blockedUp && $0.upName.lowercased() == name.lowercased() }.sorted { $0.timestampMs > $1.timestampMs }
        let latest = matched.first
        let latestFace = matched.first { !$0.upFaceUrl.isEmpty }?.upFaceUrl ?? ""
        let cached = findAdFilterInsightSpecUpProfile(profiles: cachedUpProfiles, name: name, mid: latest?.upMid ?? 0)
        let resolvedFace = latestFace.isEmpty ? (cached?.faceUrl ?? "") : latestFace
        let latestMid = latest?.upMid ?? 0
        let resolvedMid = latestMid > 0 ? latestMid : (cached?.mid ?? 0)
        return AdFilterInsightSpecBlockedUpProfile(name: name, faceUrl: resolvedFace, mid: resolvedMid, filteredCount: matched.count)
    }
}

func resolveAdFilterInsightSpecKnownUpProfiles(records: [AdFilterInsightSpecRecord], cachedUpProfiles: [AdFilterInsightSpecUpProfile] = []) -> [AdFilterInsightSpecUpProfile] {
    let recordProfiles: [AdFilterInsightSpecUpProfile] = records.sorted { $0.timestampMs > $1.timestampMs }.compactMap { record in
        if record.upName.isEmpty || (record.upFaceUrl.isEmpty && record.upMid <= 0) { return nil }
        return AdFilterInsightSpecUpProfile(name: record.upName, faceUrl: record.upFaceUrl, mid: record.upMid, updatedAtMs: record.timestampMs)
    }
    return mergeAdFilterInsightSpecUpProfiles(recordProfiles + cachedUpProfiles)
}

func resolveAdFilterInsightSpecSummary(records: [AdFilterInsightSpecRecord], blockedUpNames: [String], cachedUpProfiles: [AdFilterInsightSpecUpProfile] = [], recentLimit: Int = 6) -> AdFilterInsightSpecSummary {
    let sorted = records.sorted { $0.timestampMs > $1.timestampMs }
    let safeLimit = max(1, recentLimit)
    let upProfiles = resolveAdFilterInsightSpecKnownUpProfiles(records: records, cachedUpProfiles: cachedUpProfiles)
    let blocked = resolveAdFilterInsightSpecBlockedUpProfiles(records: records, blockedUpNames: blockedUpNames, cachedUpProfiles: upProfiles)
    return AdFilterInsightSpecSummary(totalFilteredCount: records.count, blockedUpCount: blockedUpNames.count, sponsoredRecords: Array(sorted.filter { $0.reasonType == .sponsored }.prefix(safeLimit)), clickbaitRecords: Array(sorted.filter { $0.reasonType == .clickbait }.prefix(safeLimit)), lowViewRecords: Array(sorted.filter { $0.reasonType == .lowView }.prefix(safeLimit)), customKeywordRecords: Array(sorted.filter { $0.reasonType == .customKeyword || $0.reasonType == .tagKeyword }.prefix(safeLimit)), upProfiles: upProfiles, blockedUpProfiles: blocked)
}

func resolveAdFilterInsightSpecRecordUpFaceUrl(record: AdFilterInsightSpecRecord, upProfiles: [AdFilterInsightSpecUpProfile]) -> String {
    if !record.upFaceUrl.isEmpty { return record.upFaceUrl }
    return findAdFilterInsightSpecUpProfile(profiles: upProfiles, name: record.upName, mid: record.upMid)?.faceUrl ?? ""
}

func findAdFilterInsightSpecUpProfile(profiles: [AdFilterInsightSpecUpProfile], name: String, mid: Int64) -> AdFilterInsightSpecUpProfile? {
    if let byMid = profiles.first(where: { !$0.faceUrl.isEmpty && mid > 0 && $0.mid == mid }) { return byMid }
    return profiles.first { !$0.faceUrl.isEmpty && $0.name.lowercased() == name.lowercased() }
}

func isSameAdFilterInsightSpecUpProfile(_ first: AdFilterInsightSpecUpProfile, _ second: AdFilterInsightSpecUpProfile) -> Bool {
    (first.mid > 0 && second.mid > 0 && first.mid == second.mid) || first.name.lowercased() == second.name.lowercased()
}

func mergeAdFilterInsightSpecUpProfiles(_ profiles: [AdFilterInsightSpecUpProfile]) -> [AdFilterInsightSpecUpProfile] {
    var merged: [AdFilterInsightSpecUpProfile] = []
    for profile in profiles.filter({ !$0.name.isEmpty }).sorted(by: { $0.updatedAtMs > $1.updatedAtMs }) {
        if let index = merged.firstIndex(where: { isSameAdFilterInsightSpecUpProfile($0, profile) }) {
            let existing = merged[index]
            merged[index] = AdFilterInsightSpecUpProfile(name: existing.name.isEmpty ? profile.name : existing.name, faceUrl: existing.faceUrl.isEmpty ? profile.faceUrl : existing.faceUrl, mid: existing.mid > 0 ? existing.mid : profile.mid, updatedAtMs: max(existing.updatedAtMs, profile.updatedAtMs))
        } else {
            merged.append(profile)
        }
    }
    return merged
}

func resolveAdFilterInsightSpecRecordDedupKey(_ record: AdFilterInsightSpecRecord) -> String {
    record.reasonType.rawValue + ":" + record.bvid + ":" + String(record.cid) + ":" + record.videoTitle + ":" + String(record.upMid)
}

func resolveAdFilterInsightSpecNextRecordsAppend(_ existing: [AdFilterInsightSpecRecord], newRecord: AdFilterInsightSpecRecord) -> [AdFilterInsightSpecRecord] {
    var seen = Set<String>()
    var result: [AdFilterInsightSpecRecord] = []
    for record in [newRecord] + existing {
        let key = resolveAdFilterInsightSpecRecordDedupKey(record)
        if seen.insert(key).inserted { result.append(record) }
    }
    return Array(result.sorted { $0.timestampMs > $1.timestampMs }.prefix(AD_FILTER_INSIGHT_SPEC_HISTORY_LIMIT))
}

func resolveAdFilterInsightSpecNextUpProfiles(_ existing: [AdFilterInsightSpecUpProfile], incoming: [AdFilterInsightSpecUpProfile]) -> [AdFilterInsightSpecUpProfile] {
    let valid = incoming.filter { !$0.name.isEmpty && (!$0.faceUrl.isEmpty || $0.mid > 0) }
    if valid.isEmpty { return existing }
    return Array(mergeAdFilterInsightSpecUpProfiles(valid + existing).sorted { $0.updatedAtMs > $1.updatedAtMs }.prefix(AD_FILTER_INSIGHT_SPEC_UP_PROFILE_LIMIT))
}

func shouldRecoverAdFilterInsightSpecStoreOnDecodeFailure() -> Bool {
    true
}