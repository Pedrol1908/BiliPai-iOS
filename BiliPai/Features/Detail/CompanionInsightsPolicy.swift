import Foundation

/// 上游 video/companion/CompanionInsights.kt 的 Swift 对照：伴侣洞察类型（评论总结/观点对照/弹幕梗解释/弹幕高能）、目标身份与弹幕峰值结构。
struct CompanionInsightKindSpec: Equatable {
    var id: String
    var title: String
    var prompt: String
}

let COMPANION_INSIGHT_KINDS: [CompanionInsightKindSpec] = [
    CompanionInsightKindSpec(id: "COMMENTS", title: "评论总结", prompt: "总结这些评论中的主要观点、分歧和有用补充，注明样本局限。"),
    CompanionInsightKindSpec(id: "COMPARE", title: "观点对照", prompt: "对照热评和最新评论的观点，列出共识、分歧和各方理由，引用对应样本编号。"),
    CompanionInsightKindSpec(id: "MEMES", title: "弹幕梗解释", prompt: "刚才大家在刷什么梗？结合附近字幕解释含义、使用场景及可能的出处，不确定时明确说明。"),
    CompanionInsightKindSpec(id: "PEAKS", title: "弹幕高能", prompt: "按时间解读这段视频的弹幕高能时刻。区分弹幕密度与对剧情的推测。")
]

struct CompanionInsightTargetSpec: Equatable {
    var bvid: String
    var cid: Int64
    var aid: Int64
    var accountScope: String
    var generation: Int64
}

struct DanmakuPeakSpec: Equatable { var startSec: Int64; var count: Int }

func resolveCompanionInsightKinds() -> [CompanionInsightKindSpec] { COMPANION_INSIGHT_KINDS }

func shouldUseCompanionInsightTarget(_ target: CompanionInsightTargetSpec, currentAccountScope: String, currentGeneration: Int64) -> Bool {
    !target.bvid.isEmpty && target.cid > 0 && target.accountScope == currentAccountScope && target.generation == currentGeneration
}

func resolveDanmakuPeaks(bucketCounts: [Int], threshold: Int = 3) -> [DanmakuPeakSpec] {
    bucketCounts.enumerated().compactMap { index, count in
        count >= max(threshold, 1) ? DanmakuPeakSpec(startSec: Int64(index) * 60, count: count) : nil
    }
}