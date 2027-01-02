import Foundation

/// 上游 home/HomeRecommendDedupeStore.kt 的纯逻辑部分：按统一 av 号计数与冷却的推荐去重引擎、回填与次数角标。
let HOME_RECOMMEND_DEDUPE_SECONDS_PER_DAY: Int64 = 86_400
let HOME_RECOMMEND_DEDUPE_MAX_ENTRIES = 100_000

struct HomeRecommendDedupeEntry: Equatable {
    var count: Int
    var lastUpdatedSec: Int64
}

struct HomeRecommendDedupeVideo: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var badges: [String] = []
}

struct HomeRecommendDedupeFilterResult: Equatable {
    var kept: [HomeRecommendDedupeVideo]
    var hidden: [HomeRecommendDedupeVideo]
}

private let bvAlphabet = Array("fZodR9XQDSUm21yCkr6zBqiveYah8bt4xsWpHnJE7jL5VG3guMTKNPAwcF")
private let bvIndexMap: [Character: Int] = {
    var map: [Character: Int] = [:]
    for (i, ch) in bvAlphabet.enumerated() { map[ch] = i }
    return map
}()

func bvStringToAv(_ raw: String) -> Int64 {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.lowercased().hasPrefix("bv"), trimmed.count >= 12 else { return 0 }
    let chars = Array(trimmed)
    let positions = [11, 10, 9, 8, 14, 7]
    var value: Int64 = 0
    var multiplier: Int64 = 1
    for pos in positions {
        guard pos < chars.count, let digit = bvIndexMap[chars[pos]] else { return 0 }
        value += Int64(digit) * multiplier
        multiplier *= 58
    }
    let result = (value - 8728348608) ^ 177451812
    return result > 0 ? result : 0
}

func resolveVideoDedupeAid(_ video: HomeRecommendDedupeVideo) -> Int64 {
    if video.aid > 0 { return video.aid }
    let raw = video.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if raw.isEmpty { return 0 }
    if raw.lowercased().hasPrefix("av"), let aid = Int64(raw.dropFirst(2)), aid > 0 { return aid }
    if raw.lowercased().hasPrefix("bv") { return bvStringToAv(raw) }
    return 0
}

func formatDedupeCountBadge(_ count: Int) -> String { "×\(count)" }

func isDedupeCountBadgeLabel(_ label: String) -> Bool {
    guard label.hasPrefix("×"), label.count > 1 else { return false }
    return label.dropFirst().allSatisfy { $0.isNumber }
}

func applyDedupeCountBadge(_ video: HomeRecommendDedupeVideo, count: Int, showBadge: Bool) -> HomeRecommendDedupeVideo {
    let cleaned = video.badges.filter { !isDedupeCountBadgeLabel($0) }
    let nextBadges = (showBadge && count > 0) ? cleaned + [formatDedupeCountBadge(count)] : cleaned
    if nextBadges == video.badges { return video }
    var copy = video
    copy.badges = nextBadges
    return copy
}

/// 统一归并网页端 BV 号与手机端 av 号，支持超过冷却天数自动清零计数。
final class HomeRecommendDedupeEngine {
    private let maxEntries: Int
    private var entries: [Int64: HomeRecommendDedupeEntry] = [:]
    private var order: [Int64] = []

    init(maxEntries: Int = HOME_RECOMMEND_DEDUPE_MAX_ENTRIES) {
        self.maxEntries = maxEntries
    }

    var size: Int { entries.count }

    func snapshot() -> [Int64: HomeRecommendDedupeEntry] { entries }

    func loadEntries(_ loaded: [Int64: HomeRecommendDedupeEntry], cooldownDays: Int, nowSec: Int64) {
        entries = loaded
        order = loaded.keys.sorted()
        _ = pruneExpiredAndCap(cooldownDays: cooldownDays, nowSec: nowSec)
    }

    func clear() {
        entries.removeAll()
        order.removeAll()
    }

    func currentCount(aid: Int64, cooldownDays: Int, nowSec: Int64) -> Int {
        if aid <= 0 { return 0 }
        guard let entry = entries[aid] else { return 0 }
        let cooldownSec = Int64(max(cooldownDays, 1)) * HOME_RECOMMEND_DEDUPE_SECONDS_PER_DAY
        if nowSec - entry.lastUpdatedSec >= cooldownSec {
            entries.removeValue(forKey: aid)
            order.removeAll { $0 == aid }
            return 0
        }
        return entry.count
    }

    func filterCandidates(videos: [HomeRecommendDedupeVideo], maxImpressions: Int, cooldownDays: Int, nowSec: Int64) -> HomeRecommendDedupeFilterResult {
        if videos.isEmpty || maxImpressions <= 0 || cooldownDays <= 0 { return HomeRecommendDedupeFilterResult(kept: videos, hidden: []) }
        let cooldownSec = Int64(cooldownDays) * HOME_RECOMMEND_DEDUPE_SECONDS_PER_DAY
        var kept: [HomeRecommendDedupeVideo] = []
        var hidden: [HomeRecommendDedupeVideo] = []
        for video in videos {
            let aid = resolveVideoDedupeAid(video)
            if aid <= 0 { kept.append(video); continue }
            guard let entry = entries[aid] else { kept.append(video); continue }
            if nowSec - entry.lastUpdatedSec >= cooldownSec {
                entries.removeValue(forKey: aid)
                order.removeAll { $0 == aid }
                kept.append(video)
            } else if entry.count >= maxImpressions {
                hidden.append(video)
            } else {
                kept.append(video)
            }
        }
        return HomeRecommendDedupeFilterResult(kept: kept, hidden: hidden)
    }

    /// 当整批候选全部命中冷却（或补拉后仍不足）时，按冷却最早到期/计数最低回填，避免白屏。
    func pickFallbackVideos(hidden: [HomeRecommendDedupeVideo], neededCount: Int) -> [HomeRecommendDedupeVideo] {
        if hidden.isEmpty || neededCount <= 0 { return [] }
        return hidden.sorted { a, b in
            let ea = entries[resolveVideoDedupeAid(a)], eb = entries[resolveVideoDedupeAid(b)]
            let ta = ea?.lastUpdatedSec ?? 0, tb = eb?.lastUpdatedSec ?? 0
            if ta != tb { return ta < tb }
            return (ea?.count ?? 0) < (eb?.count ?? 0)
        }.prefix(neededCount).map { $0 }
    }

    /// 仅对最终实际展示到首页推荐流的视频累加计数。
    func recordImpressions(videos: [HomeRecommendDedupeVideo], maxImpressions: Int, cooldownDays: Int, nowSec: Int64) -> [Int64: Int] {
        if videos.isEmpty { return [:] }
        let cooldownSec = Int64(max(cooldownDays, 1)) * HOME_RECOMMEND_DEDUPE_SECONDS_PER_DAY
        var updatedCounts: [Int64: Int] = [:]
        var seenInBatch = Set<Int64>()
        for video in videos {
            let aid = resolveVideoDedupeAid(video)
            if aid <= 0 || !seenInBatch.insert(aid).inserted { continue }
            let existing = entries[aid]
            var nextCount: Int
            if existing == nil || nowSec - (existing?.lastUpdatedSec ?? 0) >= cooldownSec { nextCount = 1 }
            else {
                nextCount = (existing?.count ?? 0) + 1
                if maxImpressions > 0 { nextCount = min(nextCount, maxImpressions) }
            }
            entries[aid] = HomeRecommendDedupeEntry(count: nextCount, lastUpdatedSec: nowSec)
            if !order.contains(aid) { order.append(aid) }
            updatedCounts[aid] = nextCount
        }
        _ = pruneExpiredAndCap(cooldownDays: cooldownDays, nowSec: nowSec)
        return updatedCounts
    }

    @discardableResult
    func pruneExpiredAndCap(cooldownDays: Int, nowSec: Int64) -> Bool {
        var changed = false
        let cooldownSec = Int64(max(cooldownDays, 1)) * HOME_RECOMMEND_DEDUPE_SECONDS_PER_DAY
        for (aid, entry) in entries where nowSec - entry.lastUpdatedSec >= cooldownSec {
            entries.removeValue(forKey: aid)
            order.removeAll { $0 == aid }
            changed = true
        }
        while entries.count > maxEntries, let oldest = order.first {
            order.removeFirst()
            if entries.removeValue(forKey: oldest) != nil { changed = true }
        }
        return changed
    }
}