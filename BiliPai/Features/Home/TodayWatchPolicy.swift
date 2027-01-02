import Foundation

/// 上游 home/TodayWatchPolicy.kt 的纯策略部分：时长筛选、时长估算/格式化、上下文标题、创作者/惩罚信号与对数饱和归一化。
let TODAY_WATCH_RECENT_CREATOR_WEIGHT: Double = 0.65
let TODAY_WATCH_PERSISTED_CREATOR_WEIGHT: Double = 0.35
let TODAY_WATCH_COMPLETED_WATCH_THRESHOLD: Double = 0.8
let TODAY_WATCH_TOP_PREVIEW_LIMIT = 6
let TODAY_WATCH_TOP_PREVIEW_REPEAT_LIMIT = 2
let TODAY_WATCH_AFFINITY_CONFIDENCE_PRIOR: Double = 0.65

enum TodayWatchDurationFilter: String, CaseIterable, Equatable {
    case all = "ALL"
    case quick = "QUICK"
    case mealtime = "MEALTIME"
    case deep = "DEEP"

    var label: String {
        switch self {
        case .all: return "全部"
        case .quick: return "10分内"
        case .mealtime: return "10–25分"
        case .deep: return "25分+"
        }
    }
}

struct TodayWatchVideoInput: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var pic: String = ""
    var ownerName: String = ""
    var ownerFace: String = ""
    var ownerMid: Int64 = 0
    var duration: Int = 0
    var viewAt: Int64 = 0
    var progress: Int64 = 0
    var viewCount: Int64 = 0
    var likeCount: Int64 = 0
    var coinCount: Int64 = 0
    var favoriteCount: Int64 = 0
    var shareCount: Int64 = 0
}

func filterTodayWatchQueueByDuration(_ videos: [TodayWatchVideoInput], filter: TodayWatchDurationFilter) -> [TodayWatchVideoInput] {
    switch filter {
    case .all: return videos
    case .quick: return videos.filter { (1...600).contains($0.duration) }
    case .mealtime: return videos.filter { (601...1500).contains($0.duration) }
    case .deep: return videos.filter { $0.duration > 1500 }
    }
}

func estimateTodayWatchQueueMinutes(_ videos: [TodayWatchVideoInput]) -> Int {
    let totalSec = videos.reduce(Int64(0)) { $0 + Int64(max($1.duration, 0)) }
    if totalSec <= 0 { return 0 }
    return max(Int((totalSec + 30) / 60), 1)
}

struct TodayWatchPlaylistRef: Equatable {
    var bvid: String
    var cid: Int64
    var title: String
    var cover: String
    var owner: String
    var ownerFace: String
    var duration: Int64
}

/// 按 bvid 去重并生成播放列表项，标题为空时回退 bvid。
func buildTodayWatchPlaylistItems(_ videos: [TodayWatchVideoInput]) -> [TodayWatchPlaylistRef] {
    var seen = Set<String>()
    var result: [TodayWatchPlaylistRef] = []
    for video in videos {
        let bvid = video.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if bvid.isEmpty || !seen.insert(bvid).inserted { continue }
        result.append(TodayWatchPlaylistRef(bvid: bvid, cid: max(video.cid, 0), title: video.title.isEmpty ? bvid : video.title, cover: video.pic, owner: video.ownerName, ownerFace: video.ownerFace, duration: Int64(max(video.duration, 0))))
    }
    return result
}

func resolveTodayWatchContextHeadline(mode: TodayWatchMode, nightSignalUsed: Bool, hourOfDay: Int) -> String {
    if nightSignalUsed || hourOfDay >= 23 || hourOfDay < 5 {
        return mode == .relax ? "夜深了，为你挑了轻松短片" : "深夜轻学习，节奏更柔和"
    }
    if (11...13).contains(hourOfDay) && mode == .relax { return "午间下饭时光，挑一支顺眼的慢慢看" }
    if (6...10).contains(hourOfDay) {
        return mode == .learn ? "清晨状态正好，来点干货内容" : "早安，先看支轻快视频醒醒神"
    }
    if mode == .learn { return "按你的常看领域与完播节奏挑出深度学习单" }
    return "结合近期完播习惯与宝藏互动率为你定制"
}

struct TodayWatchCreatorSignal: Equatable {
    var mid: Int64
    var name: String = ""
    var score: Double
    var watchCount: Int = 1
}

struct TodayWatchPenaltySignals: Equatable {
    var consumedBvids: Set<String> = []
    var dislikedBvids: Set<String> = []
    var dislikedCreatorMids: Set<Int64> = []
    var dislikedKeywords: Set<String> = []
}

func shouldEnableTodayWatchUpRankClick(_ upRank: TodayUpRank) -> Bool {
    upRank.mid > 0
}

/// 对数饱和归一化：score -> log1p / log1p(max)，空对象返回空。
func normalizeLogSaturatedScores(_ scores: [Int64: Double]) -> [Int64: Double] {
    let positive = scores.values.filter { $0 > 0 }
    guard let maxScore = positive.max(), maxScore > 0 else { return [:] }
    let denominator = log1p(maxScore)
    var result: [Int64: Double] = [:]
    for (key, value) in scores where value > 0 { result[key] = log1p(value) / denominator }
    return result
}

func normalizeLogSaturatedScores(_ scores: [String: Double]) -> [String: Double] {
    let positive = scores.values.filter { $0 > 0 }
    guard let maxScore = positive.max(), maxScore > 0 else { return [:] }
    let denominator = log1p(maxScore)
    var result: [String: Double] = [:]
    for (key, value) in scores where value > 0 { result[key] = log1p(value) / denominator }
    return result
}

func estimateCompletionRatio(_ video: TodayWatchVideoInput) -> Double {
    if video.duration <= 0 { return 0 }
    return min(max(Double(video.progress) / Double(video.duration), 0), 1)
}

func estimatePreferredDurationMinutes(_ history: [TodayWatchVideoInput]) -> Double {
    var weightedTotal = 0.0
    var weightSum = 0.0
    for item in history where item.duration > 0 {
        let completion = estimateCompletionRatio(item)
        let weight = 0.2 + completion
        weightedTotal += Double(item.duration) / 60 * weight
        weightSum += weight
    }
    return weightSum > 0 ? weightedTotal / weightSum : 12
}

func durationComfortScore(durationSeconds: Int, preferredMinutes: Double) -> Double {
    let minutes = Double(max(durationSeconds, 0)) / 60
    let preferred = max(preferredMinutes, 1)
    let ratio = minutes / preferred
    return max(0, 1 - abs(log(max(ratio, 0.01))) * 0.45)
}

func modeFitScore(video: TodayWatchVideoInput, mode: TodayWatchMode, eyeCareNightActive: Bool) -> Double {
    let isLong = video.duration > 1500
    let isShort = (1...600).contains(video.duration)
    if mode == .learn { return isLong ? 0.9 : (video.duration > 600 ? 0.7 : 0.35) }
    if eyeCareNightActive { return isShort ? 1.0 : 0.3 }
    return isShort ? 0.8 : 0.5
}

func matchesDislikedKeyword(_ video: TodayWatchVideoInput, keywords: Set<String>) -> Bool {
    if keywords.isEmpty { return false }
    let title = video.title.lowercased()
    return keywords.contains { !$0.isEmpty && title.contains($0) }
}

/// 从标题/分区提取主题键（简化版：中文二字切片 + 常见领域词兜底）。
func resolveTodayWatchTopicKeys(_ video: TodayWatchVideoInput) -> Set<String> {
    let text = (video.title + " " + video.ownerName).lowercased()
    var keys = Set<String>()
    let domainMap: [(String, String)] = [("动画", "anime"), ("番剧", "anime"), ("游戏", "game"), ("知识", "knowledge"), ("科技", "tech"), ("数码", "tech"), ("音乐", "music"), ("美食", "food"), ("生活", "life"), ("电影", "film"), ("影视", "film")]
    for (keyword, topic) in domainMap where text.contains(keyword) { keys.insert(topic) }
    let cleaned = text.filter { $0.isLetter || $0.isNumber }
    let chars = Array(cleaned)
    if chars.count >= 2 {
        for i in 0..<(chars.count - 1) { keys.insert(String(chars[i...i + 1])) }
    }
    return keys
}

/// 今日推荐单 V3 的特征权重（按策略与是否有个人信号动态分配）。
func resolveEffectiveTodayWatchStrategyWeights(hasPersonalSignals: Bool, strategy: String) -> (interest: Double, mode: Double, freshness: Double, quality: Double, exploration: Double, diversity: Double) {
    var interest = 0.34, mode = 0.18, freshness = 0.14, quality = 0.18, exploration = 0.08, diversity = 0.08
    if !hasPersonalSignals { interest = 0.12; mode = 0.20; freshness = 0.24; quality = 0.22; exploration = 0.14; diversity = 0.08 }
    switch strategy.uppercased() {
    case "EXPLORE":
        exploration += 0.10; interest = max(interest - 0.05, 0); freshness = max(freshness - 0.03, 0)
    case "FAMILIAR":
        interest += 0.08; exploration = max(exploration - 0.04, 0); freshness = max(freshness - 0.02, 0)
    case "QUALITY":
        quality += 0.08; interest = max(interest - 0.04, 0); exploration = max(exploration - 0.02, 0)
    default: break
    }
    let sum = interest + mode + freshness + quality + exploration + diversity
    return (interest / sum, mode / sum, freshness / sum, quality / sum, exploration / sum, diversity / sum)
}

/// 选取待展示的 UP 排行：按分数降序，同 UP 去重，最多 limit 个。
func resolveTodayWatchUpRanks(_ signals: [TodayWatchCreatorSignal], limit: Int = 5) -> [TodayUpRank] {
    if limit <= 0 { return [] }
    var best: [Int64: TodayWatchCreatorSignal] = [:]
    for signal in signals where signal.mid > 0 {
        if let existing = best[signal.mid], existing.score >= signal.score { continue }
        best[signal.mid] = signal
    }
    return best.values.sorted { $0.score > $1.score }.prefix(limit).map { TodayUpRank(mid: $0.mid, name: $0.name, score: $0.score, watchCount: $0.watchCount) }
}