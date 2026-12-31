import Foundation

/// 上游 download/BatchDownloadCandidateLoader.kt 的 Swift 对照：仅补取缺少分 P 的稿件详情、最多 4 并发、失败集合与详情合并。
struct BatchDownloadDetailInfo: Equatable {
    let bvid: String
    let pages: [Int64]
    let episodes: [BatchDownloadEpisodeRef]

    init(bvid: String, pages: [Int64] = [], episodes: [BatchDownloadEpisodeRef] = []) {
        self.bvid = bvid
        self.pages = pages
        self.episodes = episodes
    }
}

struct BatchDownloadEpisodeRef: Equatable {
    let bvid: String
    let pageCids: [Int64]

    init(bvid: String, pageCids: [Int64] = []) {
        self.bvid = bvid
        self.pageCids = pageCids
    }
}

struct BatchDownloadLoadOutcome<Candidate: Equatable>: Equatable {
    let candidates: [Candidate]
    let detailsByBvid: [String: BatchDownloadDetailInfo]
    let failedBvids: Set<String>
}

func resolveMissingBatchDownloadBvids(info: BatchDownloadDetailInfo, knownDetails: [String: BatchDownloadDetailInfo] = [:]) -> [String] {
    var order: [String] = []
    var grouped: [String: [BatchDownloadEpisodeRef]] = [:]
    for episode in info.episodes {
        let bvid = episode.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if grouped[bvid] == nil { order.append(bvid) }
        grouped[bvid, default: []].append(episode)
    }
    return order.filter { bvid in
        if bvid.isEmpty { return false }
        if knownDetails[bvid]?.pages.contains(where: { $0 > 0 }) == true { return false }
        let entries = grouped[bvid] ?? []
        if entries.flatMap({ $0.pageCids }).contains(where: { $0 > 0 }) { return false }
        if bvid == info.bvid && info.pages.contains(where: { $0 > 0 }) { return false }
        return true
    }
}

func mergeBatchDownloadDetails<Candidate: Equatable>(info: BatchDownloadDetailInfo, knownDetails: [String: BatchDownloadDetailInfo], loaded: [(bvid: String, detail: BatchDownloadDetailInfo?)], resolveCandidates: (BatchDownloadDetailInfo, [String: BatchDownloadDetailInfo]) -> [Candidate]) -> BatchDownloadLoadOutcome<Candidate> {
    var details = knownDetails
    var failed: Set<String> = []
    for entry in loaded {
        if let detail = entry.detail, detail.bvid == entry.bvid, detail.pages.contains(where: { $0 > 0 }) {
            details[entry.bvid] = detail
        } else {
            failed.insert(entry.bvid)
        }
    }
    return BatchDownloadLoadOutcome(candidates: resolveCandidates(info, details), detailsByBvid: details, failedBvids: failed)
}

func loadBatchDownloadCandidates<Candidate: Equatable>(info: BatchDownloadDetailInfo, knownDetails: [String: BatchDownloadDetailInfo] = [:], maxConcurrent: Int = 4, loadDetail: @escaping (String) async throws -> BatchDownloadDetailInfo?, resolveCandidates: @escaping (BatchDownloadDetailInfo, [String: BatchDownloadDetailInfo]) -> [Candidate]) async -> BatchDownloadLoadOutcome<Candidate> {
    let missing = resolveMissingBatchDownloadBvids(info: info, knownDetails: knownDetails)
    var loaded: [(bvid: String, detail: BatchDownloadDetailInfo?)] = []
    let limit = max(maxConcurrent, 1)
    await withTaskGroup(of: (String, BatchDownloadDetailInfo?).self) { group in
        var nextIndex = 0
        while nextIndex < min(limit, missing.count) {
            let bvid = missing[nextIndex]
            nextIndex += 1
            group.addTask {
                let detail = try? await loadDetail(bvid)
                return (bvid, detail)
            }
        }
        while let result = await group.next() {
            loaded.append((bvid: result.0, detail: result.1))
            if nextIndex < missing.count {
                let bvid = missing[nextIndex]
                nextIndex += 1
                group.addTask {
                    let detail = try? await loadDetail(bvid)
                    return (bvid, detail)
                }
            }
        }
    }
    return mergeBatchDownloadDetails(info: info, knownDetails: knownDetails, loaded: loaded, resolveCandidates: resolveCandidates)
}