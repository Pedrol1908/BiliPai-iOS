import Foundation

/// 上游 TodayWatchRecommendationBuilder.kt 的 Swift 对照：推荐插件结果到今日推荐计划（模式/UP 排行/队列/解释/分数/置信度）映射。
struct TodayUpRank: Equatable {
    let mid: Int64
    let name: String
    let score: Double
    let watchCount: Int
}

enum TodayWatchMode: Equatable {
    case relax, learn
}

struct TodayWatchRecommendationPlan: Equatable {
    let mode: TodayWatchMode
    let upRanks: [TodayUpRank]
    let videoQueue: [String]
    let explanationByBvid: [String: String]
    let scoreByBvid: [String: Double]
    let confidenceByBvid: [String: Double]
    let historySampleCount: Int
    let nightSignalUsed: Bool
    let generatedAt: Int64
}

struct RecommendationGroupItem: Equatable {
    var id: String = ""
    var title: String = ""
    var score: Double? = nil
    var watchCount: Int? = nil
}

struct RecommendationGroup: Equatable {
    var id: String = ""
    var items: [RecommendationGroupItem] = []
}

struct RecommendationResultItem: Equatable {
    var videoBvid: String = ""
    var explanation: String = ""
    var score: Double = 0
    var confidence: Double = 0
}

struct RecommendationResult: Equatable {
    var mode: String = "RELAX"
    var groups: [RecommendationGroup] = []
    var items: [RecommendationResultItem] = []
    var historySampleCount: Int = 0
    var eyeCareNightActive: Bool = false
    var generatedAt: Int64 = 0
}

enum TodayWatchRecommendationBuilder {
    private static func toTodayWatchMode(_ mode: String) -> TodayWatchMode {
        mode.uppercased() == "LEARN" ? .learn : .relax
    }

    private static func toTodayUpRanks(_ group: RecommendationGroup?) -> [TodayUpRank] {
        (group?.items ?? []).compactMap { item in
            guard let mid = Int64(item.id) else { return nil }
            return TodayUpRank(mid: mid, name: item.title, score: item.score ?? 0, watchCount: item.watchCount ?? 1)
        }
    }

    static func buildTodayWatchRecommendation(_ result: RecommendationResult) -> TodayWatchRecommendationPlan {
        let creatorGroup = result.groups.first(where: { $0.id == "preferred_creators" })
        var explanationByBvid: [String: String] = [:]
        var scoreByBvid: [String: Double] = [:]
        var confidenceByBvid: [String: Double] = [:]
        for item in result.items {
            explanationByBvid[item.videoBvid] = item.explanation
            scoreByBvid[item.videoBvid] = item.score
            confidenceByBvid[item.videoBvid] = item.confidence
        }
        return TodayWatchRecommendationPlan(mode: toTodayWatchMode(result.mode), upRanks: toTodayUpRanks(creatorGroup), videoQueue: result.items.map { $0.videoBvid }, explanationByBvid: explanationByBvid, scoreByBvid: scoreByBvid, confidenceByBvid: confidenceByBvid, historySampleCount: result.historySampleCount, nightSignalUsed: result.eyeCareNightActive, generatedAt: result.generatedAt)
    }
}