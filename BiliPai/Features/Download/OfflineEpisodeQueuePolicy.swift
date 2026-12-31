import Foundation

/// 上游 OfflineEpisodeQueuePolicy.kt 的 Swift 对照：离线剧集队列去重排序、集数解析、显示标题与播完后续播。
struct OfflineQueueTask: Equatable {
    var id: String = ""
    var bvid: String = ""
    var cid: Int64 = 0
    var isAudioOnly: Bool = false
    var createdAt: Int64 = 0
    var episodeSortIndex: Int = 0
    var episodeLabel: String? = nil
    var title: String = ""
    var groupTitle: String? = nil
    var groupBucketKey: String? = nil
    var resumePositionMs: Int64 = 0
}

enum OfflineCompletionBehavior: Equatable {
    case stop, repeatCurrent, autoContinue, playNextInPlaylist, playNextInPlaylistLoop
}

enum OfflineEpisodeQueuePolicy {
    private static func resolveDownloadGroupBucketKey(_ task: OfflineQueueTask) -> String {
        if let key = task.groupBucketKey, !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return key }
        return task.bvid.isEmpty ? task.id : task.bvid
    }

    private static func isDownloadTaskPlayableOffline(_ task: OfflineQueueTask) -> Bool {
        !task.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !task.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private static func firstMatchInt(_ pattern: String, in text: String) -> Int? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(location: 0, length: (text as NSString).length)
        guard let match = regex.firstMatch(in: text, range: range), match.numberOfRanges > 1, let r = Range(match.range(at: 1), in: text) else { return nil }
        return Int(text[r])
    }

    static func resolveOfflineEpisodeQueue(tasks: [OfflineQueueTask], currentTask: OfflineQueueTask) -> [OfflineQueueTask] {
        let currentGroupKey = resolveDownloadGroupBucketKey(currentTask)
        let filtered = tasks.filter { candidate in
            candidate.isAudioOnly == currentTask.isAudioOnly && resolveDownloadGroupBucketKey(candidate) == currentGroupKey && isDownloadTaskPlayableOffline(candidate)
        }
        var groups: [String: [OfflineQueueTask]] = [:]
        for task in filtered { groups[task.bvid + "#" + String(task.cid), default: []].append(task) }
        let selected = groups.values.map { variants -> OfflineQueueTask in
            if let match = variants.first(where: { $0.id == currentTask.id }) { return match }
            return variants.max(by: { $0.createdAt < $1.createdAt }) ?? variants[0]
        }
        return selected.sorted { lhs, rhs in
            let lIndex = resolveOfflineEpisodeSortIndex(lhs)
            let rIndex = resolveOfflineEpisodeSortIndex(rhs)
            if lIndex != rIndex { return lIndex < rIndex }
            if lhs.createdAt != rhs.createdAt { return lhs.createdAt < rhs.createdAt }
            return lhs.cid < rhs.cid
        }
    }

    static func resolveAllOfflinePlayableTasks(tasks: [OfflineQueueTask], isAudioOnly: Bool, currentGroupKey: String? = nil, currentTaskId: String? = nil) -> [OfflineQueueTask] {
        let filtered = tasks.filter { $0.isAudioOnly == isAudioOnly && isDownloadTaskPlayableOffline($0) }
        var groups: [String: [OfflineQueueTask]] = [:]
        for task in filtered { groups[task.bvid + "#" + String(task.cid), default: []].append(task) }
        let selected = groups.values.map { variants -> OfflineQueueTask in
            if let id = currentTaskId, let match = variants.first(where: { $0.id == id }) { return match }
            return variants.max(by: { $0.createdAt < $1.createdAt }) ?? variants[0]
        }
        return selected.sorted { lhs, rhs in
            let lCurrent = currentGroupKey != nil && resolveDownloadGroupBucketKey(lhs) == currentGroupKey!
            let rCurrent = currentGroupKey != nil && resolveDownloadGroupBucketKey(rhs) == currentGroupKey!
            if lCurrent != rCurrent { return lCurrent && !rCurrent }
            let lIndex = resolveOfflineEpisodeSortIndex(lhs)
            let rIndex = resolveOfflineEpisodeSortIndex(rhs)
            if lIndex != rIndex { return lIndex < rIndex }
            return lhs.createdAt > rhs.createdAt
        }
    }

    static func resolveOfflineEpisodeSortIndex(_ task: OfflineQueueTask) -> Int {
        if task.episodeSortIndex > 0 { return task.episodeSortIndex }
        let candidates = [task.episodeLabel ?? "", task.title]
        for text in candidates {
            if let value = firstMatchInt("^\\s*[Pp](\\d+)\\b", in: text) ?? firstMatchInt("第\\s*(\\d+)\\s*[集话讲章回期]", in: text) ?? firstMatchInt("\\b[Ee][Pp]?\\s*(\\d+)\\b", in: text), value > 0 { return value }
        }
        return Int.max
    }

    static func resolveOfflinePlayerDisplayTitle(_ task: OfflineQueueTask) -> String {
        let groupTitle = (task.groupTitle ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let episode = (task.episodeLabel ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let rawTitle = task.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let leaf: String
        if !episode.isEmpty && !rawTitle.isEmpty && episode != rawTitle && !rawTitle.contains(episode) { leaf = rawTitle + " · " + episode }
        else if !episode.isEmpty { leaf = episode }
        else { leaf = rawTitle }
        if !groupTitle.isEmpty && !leaf.isEmpty && groupTitle != leaf && !leaf.hasPrefix(groupTitle) { return groupTitle + " · " + leaf }
        return leaf.isEmpty ? groupTitle : leaf
    }

    static func resolveOfflineEpisodeAfterPlayback(queue: [OfflineQueueTask], currentIndex: Int, behavior: OfflineCompletionBehavior, autoPlayEnabled: Bool) -> OfflineQueueTask? {
        if currentIndex < 0 || currentIndex >= queue.count { return nil }
        let nextEpisode = currentIndex + 1 < queue.count ? queue[currentIndex + 1] : nil
        switch behavior {
        case .repeatCurrent: return queue[currentIndex]
        case .stop: return nil
        case .autoContinue, .playNextInPlaylist: return autoPlayEnabled ? nextEpisode : nil
        case .playNextInPlaylistLoop: return autoPlayEnabled ? (nextEpisode ?? queue.first) : nil
        }
    }
}