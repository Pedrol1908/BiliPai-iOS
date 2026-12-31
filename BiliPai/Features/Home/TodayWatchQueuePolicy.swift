import Foundation

/// 上游 TodayWatchQueuePolicy.kt 的 Swift 对照：从今日推荐单消费视频并决定是否补货。
struct TodayWatchPlan: Equatable {
    var videoQueue: [FeedItem] = []
    var explanationByBvid: [String: String] = [:]
    var scoreByBvid: [String: Double] = [:]
    var confidenceByBvid: [String: Double] = [:]
}

struct TodayWatchQueueConsumeUpdate: Equatable {
    let updatedPlan: TodayWatchPlan
    let consumedApplied: Bool
    let shouldRefill: Bool
}

enum TodayWatchQueuePolicy {
    static func consumeVideo(plan: TodayWatchPlan, consumedBvid: String, queuePreviewLimit: Int) -> TodayWatchQueueConsumeUpdate {
        let bvid = consumedBvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if bvid.isEmpty || !plan.videoQueue.contains(where: { ($0.bvid ?? "") == bvid }) {
            return TodayWatchQueueConsumeUpdate(updatedPlan: plan, consumedApplied: false, shouldRefill: false)
        }
        let updatedQueue = plan.videoQueue.filter { ($0.bvid ?? "") != bvid }
        var updated = plan
        updated.videoQueue = updatedQueue
        updated.explanationByBvid.removeValue(forKey: bvid)
        updated.scoreByBvid.removeValue(forKey: bvid)
        updated.confidenceByBvid.removeValue(forKey: bvid)
        return TodayWatchQueueConsumeUpdate(updatedPlan: updated, consumedApplied: true, shouldRefill: updatedQueue.count < max(queuePreviewLimit, 1))
    }
}