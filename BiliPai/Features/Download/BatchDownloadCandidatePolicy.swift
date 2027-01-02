import Foundation

/// 上游 download/BatchDownloadCandidatePolicy.kt 的 Swift 对照：批量下载候选构建（番剧季/分 P/普通视频）、选择定位与已完成任务重新归组。
struct BatchDownloadPolicyCandidate: Equatable {
    var id: String
    var bvid: String
    var cid: Int64
    var title: String
    var label: String
    var groupKey: String = ""
    var groupTitle: String = ""
    var sectionId: Int64 = 0
    var sectionTitle: String = ""
    var episodeSortIndex: Int = 0
    var episodeCount: Int = 1
    var cover: String = ""
    var ownerName: String = ""
    var durationSeconds: Int = 0
    var isVerticalVideo: Bool = false
    var selected: Bool = false
    var aid: Int64 = 0
    var ownerFace: String = ""
}

struct BatchDownloadPageInput: Equatable {
    var cid: Int64 = 0
    var page: Int = 0
    var part: String = ""
    var duration: Int64 = 0
    var firstFrame: String = ""
}

struct BatchDownloadEpisodeInput: Equatable {
    var id: Int64 = 0
    var aid: Int64 = 0
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var arcTitle: String = ""
    var arcPic: String = ""
    var arcAid: Int64 = 0
    var arcDurationMs: Int64? = nil
    var pages: [BatchDownloadPageInput] = []
}

struct BatchDownloadSectionInput: Equatable {
    var id: Int64 = 0
    var title: String = ""
    var episodes: [BatchDownloadEpisodeInput] = []
}

struct BatchDownloadSeasonInput: Equatable {
    var id: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var sections: [BatchDownloadSectionInput] = []
}

struct BatchDownloadDetailInput: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var pic: String = ""
    var ownerName: String = ""
    var ownerFace: String = ""
    var pages: [BatchDownloadPageInput] = []
    var isVertical: Bool = false
    var ugcSeason: BatchDownloadSeasonInput? = nil
}

/// 番剧/课程批量下载条目输入。
struct BatchBangumiEpisodeInput: Equatable {
    var id: Int64 = 0
    var aid: Int64 = 0
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var longTitle: String = ""
    var cover: String = ""
    var durationMs: Int64 = 0
}

struct BatchBangumiSectionInput: Equatable {
    var id: Int64 = 0
    var title: String = ""
    var episodes: [BatchBangumiEpisodeInput] = []
}

struct BatchBangumiDetailInput: Equatable {
    var seasonId: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var upName: String = ""
    var upAvatar: String = ""
    var episodes: [BatchBangumiEpisodeInput] = []
    var sections: [BatchBangumiSectionInput] = []
}

func resolveBatchDownloadPolicyCandidates(info: BatchDownloadDetailInput, detailsByBvid: [String: BatchDownloadDetailInput] = [:]) -> [BatchDownloadPolicyCandidate] {
    let groupTitle: String = {
        let seasonTitle = info.ugcSeason?.title.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return seasonTitle.isEmpty ? info.title.trimmingCharacters(in: .whitespacesAndNewlines) : seasonTitle
    }()
    let groupKey: String
    if let season = info.ugcSeason, season.id > 0 { groupKey = "ugc:\(season.id)" } else { groupKey = "ugc:\(info.bvid)" }
    let sections = info.ugcSeason?.sections ?? []
    var pagesByBvid: [String: [BatchDownloadPageInput]] = [:]
    for section in sections {
        for episode in section.episodes {
            let bvid = episode.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !bvid.isEmpty else { continue }
            var collected = detailsByBvid[bvid]?.pages ?? []
            if bvid == info.bvid { collected.append(contentsOf: info.pages) }
            collected.append(contentsOf: episode.pages)
            var seen = Set<Int64>()
            var unique: [BatchDownloadPageInput] = []
            for page in collected where page.cid > 0 && seen.insert(page.cid).inserted { unique.append(page) }
            unique.sort { a, b in
                let pa = a.page > 0 ? a.page : Int.max, pb = b.page > 0 ? b.page : Int.max
                return pa < pb
            }
            pagesByBvid[bvid] = unique
        }
    }
    var seasonCandidates: [BatchDownloadPolicyCandidate] = []
    for section in sections {
        let sectionTitle = section.title.trimmingCharacters(in: .whitespacesAndNewlines)
        for episode in section.episodes {
            let bvid = episode.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
            if bvid.isEmpty { continue }
            let detail = detailsByBvid[bvid]
            var title = detail?.title.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if title.isEmpty { title = episode.arcTitle.trimmingCharacters(in: .whitespacesAndNewlines) }
            if title.isEmpty { title = episode.title.trimmingCharacters(in: .whitespacesAndNewlines) }
            if title.isEmpty { title = info.title }
            var cover = detail?.pic.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if cover.isEmpty { cover = episode.arcPic }
            if cover.isEmpty { cover = info.pic }
            let pages = pagesByBvid[bvid] ?? []
            let ownerName = (detail?.ownerName.isEmpty == false) ? detail!.ownerName : info.ownerName
            let ownerFace = (detail?.ownerFace.isEmpty == false) ? detail!.ownerFace : info.ownerFace
            let durationMs = episode.arcDurationMs ?? 0
            let aid: Int64 = { if let d = detail, d.aid > 0 { return d.aid }; if episode.aid > 0 { return episode.aid }; return episode.arcAid }()
            let vertical = detail?.isVertical ?? info.isVertical
            let seed = BatchDownloadPolicyCandidate(id: "\(bvid)#\(episode.cid)", bvid: bvid, cid: episode.cid, title: title, label: title, groupKey: groupKey, groupTitle: groupTitle, sectionId: section.id, sectionTitle: sectionTitle, cover: cover, ownerName: ownerName, durationSeconds: Int(max(durationMs / 1000, 0)), isVerticalVideo: vertical, selected: bvid == info.bvid && episode.cid == info.cid, aid: aid, ownerFace: ownerFace)
            if pages.isEmpty {
                if episode.cid > 0 { seasonCandidates.append(seed) }
            } else {
                for (index, page) in pages.enumerated() {
                    let pageNo = page.page > 0 ? page.page : index + 1
                    let partLabel = page.part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? title : page.part.trimmingCharacters(in: .whitespacesAndNewlines)
                    var candidate = seed
                    candidate.id = "\(bvid)#\(page.cid)"
                    candidate.cid = page.cid
                    candidate.label = pages.count > 1 ? "P\(pageNo) \(partLabel)" : title
                    candidate.durationSeconds = Int(min(max(page.duration, 0), Int64(Int.max)))
                    candidate.selected = bvid == info.bvid && page.cid == info.cid
                    seasonCandidates.append(candidate)
                }
            }
        }
    }
    // 按 id 去重并保留首次出现顺序
    var seenIds = Set<String>()
    let uniqueSeason = seasonCandidates.filter { seenIds.insert($0.id).inserted }
    if !uniqueSeason.isEmpty {
        return uniqueSeason.enumerated().map { index, candidate in
            var copy = candidate; copy.episodeSortIndex = index + 1; copy.episodeCount = uniqueSeason.count; return copy
        }
    }
    var pageCandidates: [BatchDownloadPolicyCandidate] = []
    var seenPageIds = Set<String>()
    for (index, page) in info.pages.enumerated() where page.cid > 0 {
        let pageNo = page.page > 0 ? page.page : index + 1
        let partLabel = page.part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? info.title : page.part.trimmingCharacters(in: .whitespacesAndNewlines)
        let id = "\(info.bvid)#\(page.cid)"
        if !seenPageIds.insert(id).inserted { continue }
        pageCandidates.append(BatchDownloadPolicyCandidate(id: id, bvid: info.bvid, cid: page.cid, title: info.title, label: "P\(pageNo) \(partLabel)".trimmingCharacters(in: .whitespacesAndNewlines), groupKey: "bvid:\(info.bvid)", groupTitle: info.title.trimmingCharacters(in: .whitespacesAndNewlines), episodeSortIndex: pageNo, episodeCount: 1, cover: info.pic, ownerName: info.ownerName, durationSeconds: Int(min(max(page.duration, 0), Int64(Int.max))), isVerticalVideo: info.isVertical, selected: page.cid == info.cid, aid: info.aid, ownerFace: info.ownerFace))
    }
    if !pageCandidates.isEmpty {
        return pageCandidates.map { var copy = $0; copy.episodeCount = pageCandidates.count; return copy }
    }
    return []
}

func resolveBatchDownloadPolicyCandidate(info: BatchDownloadDetailInput, targetBvid: String, targetCid: Int64) -> BatchDownloadPolicyCandidate? {
    resolveBatchDownloadPolicyCandidates(info: info).first { $0.bvid == targetBvid && $0.cid == targetCid }
}

func buildBangumiBatchDownloadPolicyCandidates(detail: BatchBangumiDetailInput, episodes: [BatchBangumiEpisodeInput], isCourse: Bool, selectedEpisodeId: Int64 = 0) -> [BatchDownloadPolicyCandidate] {
    let ownerName = detail.upName
    let ownerFace = detail.upAvatar
    let groupPrefix = isCourse ? "course" : "bangumi"
    let extraSections = detail.sections.filter { !$0.episodes.isEmpty }
    var sectionMetaByEpisodeId: [Int64: (sectionId: Int64, title: String)] = [:]
    if !extraSections.isEmpty {
        let mainLabel = isCourse ? "正课" : "正片"
        for ep in detail.episodes { if sectionMetaByEpisodeId[ep.id] == nil { sectionMetaByEpisodeId[ep.id] = (0, mainLabel) } }
        for sec in extraSections {
            let secTitle = sec.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "其他分节" : sec.title.trimmingCharacters(in: .whitespacesAndNewlines)
            for ep in sec.episodes where sectionMetaByEpisodeId[ep.id] == nil { sectionMetaByEpisodeId[ep.id] = (sec.id, secTitle) }
        }
    }
    var seen = Set<String>()
    var result: [BatchDownloadPolicyCandidate] = []
    for (index, ep) in episodes.enumerated() {
        let epBvid = ep.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "ep\(ep.id)" : ep.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackLabel = isCourse ? "第\(index + 1)讲" : "第\(index + 1)集"
        let labelParts = [ep.title, ep.longTitle].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let label = labelParts.isEmpty ? fallbackLabel : labelParts.joined(separator: " ")
        let meta = sectionMetaByEpisodeId[ep.id] ?? (0, "")
        let id = "\(epBvid)#\(ep.cid)"
        if !seen.insert(id).inserted { continue }
        result.append(BatchDownloadPolicyCandidate(id: id, bvid: epBvid, cid: ep.cid, title: detail.title.isEmpty ? label : detail.title, label: label, groupKey: "\(groupPrefix):\(detail.seasonId)", groupTitle: detail.title, sectionId: meta.sectionId, sectionTitle: meta.title, episodeSortIndex: index + 1, episodeCount: episodes.count, cover: ep.cover.isEmpty ? detail.cover : ep.cover, ownerName: ownerName, durationSeconds: Int(min(max(ep.durationMs / 1000, 0), Int64(Int.max))), isVerticalVideo: false, selected: ep.id == selectedEpisodeId, aid: ep.aid, ownerFace: ownerFace))
    }
    return result
}

struct BatchTaskRegroupInput: Equatable {
    var bvid: String
    var cid: Int64
    var isComplete: Bool = false
    var isAudioOnly: Bool = false
    var groupKey: String = ""
    var groupTitle: String = ""
    var episodeSortIndex: Int = 0
    var episodeCount: Int = 1
}

/// 已完成任务按候选重新绑定合集分组键、分组标题与集数顺序。
func regroupCompletedDownloadPolicyTasks(tasks: [String: BatchTaskRegroupInput], targetGroupKey: String, groupTitle: String, candidates: [BatchDownloadPolicyCandidate], legacyBucketKey: (BatchTaskRegroupInput) -> String?) -> [String: BatchTaskRegroupInput] {
    var candidatesByMedia: [String: BatchDownloadPolicyCandidate] = [:]
    for c in candidates { candidatesByMedia["\(c.bvid)#\(c.cid)"] = c }
    var relatedGroups = Set<String>()
    for c in candidates where !c.groupKey.isEmpty {
        relatedGroups.insert(c.groupKey)
        if c.groupKey.hasPrefix("ugc:") { relatedGroups.insert("season:" + String(c.groupKey.dropFirst(4))) }
        if c.groupKey.hasPrefix("season:") { relatedGroups.insert("ugc:" + String(c.groupKey.dropFirst(7))) }
    }
    let isCollection = relatedGroups.contains { $0.hasPrefix("ugc:") || $0.hasPrefix("season:") || $0.hasPrefix("bangumi:") || $0.hasPrefix("course:") }
    var matchingLegacyBuckets = Set<String>()
    if isCollection {
        var buckets: [String: [BatchTaskRegroupInput]] = [:]
        for task in tasks.values where !task.isAudioOnly {
            if let key = legacyBucketKey(task), key.hasPrefix("bvid:") { buckets[key, default: []].append(task) }
        }
        for (key, bucket) in buckets where bucket.allSatisfy({ candidatesByMedia["\($0.bvid)#\($0.cid)"] != nil }) { matchingLegacyBuckets.insert(key) }
    }
    var result = tasks
    for (id, task) in tasks {
        guard task.isComplete, !task.isAudioOnly, let candidate = candidatesByMedia["\(task.bvid)#\(task.cid)"] else { continue }
        let existingGroup = legacyBucketKey(task) ?? task.groupKey
        if existingGroup == targetGroupKey || relatedGroups.contains(existingGroup) || matchingLegacyBuckets.contains(existingGroup) {
            var copy = task
            copy.groupKey = targetGroupKey
            copy.groupTitle = groupTitle.isEmpty ? candidate.groupTitle : groupTitle
            copy.episodeSortIndex = candidate.episodeSortIndex
            copy.episodeCount = candidate.episodeCount
            result[id] = copy
        }
    }
    return result
}