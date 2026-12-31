import Foundation

/// 上游 ResumePlaybackPolicy.kt 的 Swift 对照：分P/合集/季候选续播建议选择与提示去重键。
struct ResumePage: Equatable {
    var cid: Int64 = 0
    var page: Int = 0
}

struct ResumeArc: Equatable {
    var title: String = ""
}

struct ResumeEpisode: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var arc: ResumeArc? = nil
}

struct ResumeSection: Equatable {
    var episodes: [ResumeEpisode] = []
}

struct ResumeUgcSeason: Equatable {
    var sections: [ResumeSection] = []
}

struct ResumeViewInfo: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var pages: [ResumePage] = []
    var ugc_season: ResumeUgcSeason? = nil
}

struct ResumePlaybackSuggestion: Equatable {
    let targetBvid: String
    let targetCid: Int64
    let targetLabel: String
    let positionMs: Int64
}

private struct ResumeProgressSource {
    let bvid: String
    let cid: Int64
    let label: String
}

private struct OrderedResumeCandidate {
    let order: Int
    let suggestion: ResumePlaybackSuggestion
}

enum ResumePlaybackPolicy {
    static func resolveResumePlaybackSuggestion(requestCid: Int64, loadedInfo: ResumeViewInfo, minResumePositionMs: Int64 = 15_000, minDeltaFromCurrentMs: Int64 = 8_000, progressLookup: (String, Int64) -> Int64) -> ResumePlaybackSuggestion? {
        let firstCid = loadedInfo.pages.first(where: { $0.cid > 0 })?.cid ?? (loadedInfo.cid > 0 ? loadedInfo.cid : 0)
        if requestCid > 0 && requestCid != firstCid { return nil }
        let currentBvid = loadedInfo.bvid
        let currentCid = loadedInfo.cid
        let currentPositionMs = (!currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && currentCid > 0) ? max(progressLookup(currentBvid, currentCid), 0) : 0

        var pageSources: [ResumeProgressSource] = []
        for (index, page) in loadedInfo.pages.enumerated() {
            if page.cid <= 0 { continue }
            let pageNo = page.page > 0 ? page.page : index + 1
            pageSources.append(ResumeProgressSource(bvid: loadedInfo.bvid, cid: page.cid, label: "P" + String(pageNo)))
        }

        var seasonEpisodeSources: [ResumeProgressSource] = []
        let episodes = (loadedInfo.ugc_season?.sections ?? []).flatMap { $0.episodes }
        for (index, episode) in episodes.enumerated() {
            let bvid = episode.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
            if bvid.isEmpty || episode.cid <= 0 { continue }
            let trimmedTitle = episode.title.trimmingCharacters(in: .whitespacesAndNewlines)
            let title = trimmedTitle.isEmpty ? (episode.arc?.title.trimmingCharacters(in: .whitespacesAndNewlines) ?? "") : trimmedTitle
            let label = title.isEmpty ? "第" + String(index + 1) + "集" : "第" + String(index + 1) + "集 " + title
            seasonEpisodeSources.append(ResumeProgressSource(bvid: bvid, cid: episode.cid, label: label))
        }

        var seenKeys = Set<String>()
        var orderedSources: [ResumeProgressSource] = []
        for source in pageSources + seasonEpisodeSources {
            let key = source.bvid + "#" + String(source.cid)
            if seenKeys.insert(key).inserted { orderedSources.append(source) }
        }
        let currentSourceIndex = orderedSources.firstIndex(where: { $0.bvid == currentBvid && $0.cid == currentCid })

        var candidates: [OrderedResumeCandidate] = []
        for (index, source) in orderedSources.enumerated() {
            if source.bvid == currentBvid && source.cid == currentCid { continue }
            let positionMs = max(progressLookup(source.bvid, source.cid), 0)
            if positionMs < minResumePositionMs { continue }
            candidates.append(OrderedResumeCandidate(order: index, suggestion: ResumePlaybackSuggestion(targetBvid: source.bvid, targetCid: source.cid, targetLabel: source.label, positionMs: positionMs)))
        }

        func score(_ candidate: OrderedResumeCandidate) -> Int {
            let isForward = currentSourceIndex != nil && candidate.order > currentSourceIndex!
            return isForward ? candidate.order + orderedSources.count : candidate.order
        }
        guard let bestCandidate = candidates.max(by: { score($0) < score($1) })?.suggestion else { return nil }
        let candidateOnlySlightlyAhead = bestCandidate.positionMs > currentPositionMs && bestCandidate.positionMs <= currentPositionMs + minDeltaFromCurrentMs
        if candidateOnlySlightlyAhead { return nil }
        return bestCandidate
    }

    static func resolveResumePlaybackPromptKey(_ suggestion: ResumePlaybackSuggestion) -> String {
        suggestion.targetBvid + "#" + String(suggestion.targetCid)
    }

    static func shouldShowResumePlaybackPrompt(suggestion: ResumePlaybackSuggestion?, promptEnabled: Bool, hasPromptedBefore: (String) -> Bool) -> Bool {
        if !promptEnabled { return false }
        guard let candidate = suggestion else { return false }
        return !hasPromptedBefore(resolveResumePlaybackPromptKey(candidate))
    }
}