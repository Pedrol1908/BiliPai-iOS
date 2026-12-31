import Foundation

/// 上游 TodayWatchCandidatePoolPolicy.kt 的 Swift 对照：今日推荐候选池签名、合并与扩展缓存复用。
struct TodayWatchExpandedCandidateCache {
    let baseSignature: String
    let candidates: [FeedItem]
    let loadedAtMillis: Int64
}

enum TodayWatchCandidatePoolPolicy {
    static let expandedCacheTTLMs: Int64 = 10 * 60 * 1000

    static func buildTodayWatchCandidateSignature(candidates: [FeedItem]) -> String {
        candidates.map { ($0.bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "|")
    }

    static func mergeTodayWatchCandidates(localCandidates: [FeedItem], expandedCandidates: [FeedItem]) -> [FeedItem] {
        var seen = Set<String>()
        var result: [FeedItem] = []
        for item in localCandidates + expandedCandidates {
            let bvid = (item.bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let title = (item.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if !bvid.isEmpty && !title.isEmpty && seen.insert(bvid).inserted { result.append(item) }
        }
        return result
    }

    static func canReuseExpandedCache(cache: TodayWatchExpandedCandidateCache?, baseSignature: String, nowMillis: Int64) -> Bool {
        guard let cache else { return false }
        let age = nowMillis - cache.loadedAtMillis
        return cache.baseSignature == baseSignature && age >= 0 && age <= expandedCacheTTLMs
    }

    static func shouldApplyBuildResult(resultGeneration: Int64, currentGeneration: Int64) -> Bool {
        resultGeneration == currentGeneration
    }
}