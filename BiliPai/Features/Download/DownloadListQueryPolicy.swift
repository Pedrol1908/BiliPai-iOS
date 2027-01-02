import Foundation

/// 上游 download/DownloadListQueryPolicy.kt 的 Swift 对照：下载列表筛选/排序（最近、最早、大小、时长、标题、状态优先）、多词查询与分 P/合集分组键。
enum DownloadListFilterMode: String, CaseIterable, Equatable {
    case all = "ALL"
    case inProgress = "IN_PROGRESS"
    case completed = "COMPLETED"
    case groups = "GROUPS"
    case audioOnly = "AUDIO_ONLY"

    var label: String {
        switch self {
        case .all: return "全部"
        case .inProgress: return "进行中"
        case .completed: return "已完成"
        case .groups: return "合集/分P"
        case .audioOnly: return "纯音频"
        }
    }
}

enum DownloadListSortOrder: String, CaseIterable, Equatable {
    case recentFirst = "recent_first"
    case oldestFirst = "oldest_first"
    case sizeDesc = "size_desc"
    case durationDesc = "duration_desc"
    case titleAsc = "title_asc"
    case statusFirst = "status_first"

    var label: String {
        switch self {
        case .recentFirst: return "最近缓存"
        case .oldestFirst: return "最早缓存"
        case .sizeDesc: return "文件从大到小"
        case .durationDesc: return "时长从长到短"
        case .titleAsc: return "标题 A-Z"
        case .statusFirst: return "下载中优先"
        }
    }

    static func fromStorageKey(_ raw: String?) -> DownloadListSortOrder {
        DownloadListSortOrder(rawValue: raw ?? "") ?? .recentFirst
    }
}

struct DownloadQueryAsset: Equatable {
    var totalBytes: Int64 = 0
    var downloadedBytes: Int64 = 0
}

struct DownloadQueryTask: Equatable {
    var id: String
    var title: String = ""
    var ownerName: String = ""
    var episodeLabel: String? = nil
    var groupTitle: String? = nil
    var groupKey: String? = nil
    var bvid: String = ""
    var qualityDesc: String = ""
    var isAudioOnly: Bool = false
    var fileSize: Int64 = 0
    var assets: [DownloadQueryAsset] = []
    var downloadedSize: Int64 = 0
    var duration: Int64 = 0
    var createdAt: Int64 = 0
    var episodeSortIndex: Int = 0
    var status: String = "QUEUED"
    var isCollectionResource: Bool = false
}

func resolveDownloadTaskSortSizeBytes(_ task: DownloadQueryTask) -> Int64 {
    if task.fileSize > 0 { return task.fileSize }
    let assetBytes = task.assets.reduce(Int64(0)) { sum, asset in sum + max(asset.totalBytes, asset.downloadedBytes, 0) }
    return max(max(task.downloadedSize, 0), assetBytes)
}

func resolveDownloadStatusSortRank(_ status: String) -> Int {
    switch status.uppercased() {
    case "DOWNLOADING", "MERGING": return 0
    case "QUEUED", "PENDING": return 1
    case "PAUSED": return 2
    case "FAILED": return 3
    case "COMPLETED": return 4
    default: return 4
    }
}

func matchesDownloadTaskQuery(_ task: DownloadQueryTask, query: String, pinyinMatcher: (String, String) -> Bool = { src, tok in src.localizedCaseInsensitiveContains(tok) }) -> Bool {
    let tokens = query.trimmingCharacters(in: .whitespacesAndNewlines).split(whereSeparator: { $0.isWhitespace }).map(String.init).filter { !$0.isEmpty }
    if tokens.isEmpty { return true }
    return tokens.allSatisfy { token in
        if pinyinMatcher(task.title, token) { return true }
        if !task.ownerName.isEmpty && pinyinMatcher(task.ownerName, token) { return true }
        if let episode = task.episodeLabel, !episode.isEmpty && pinyinMatcher(episode, token) { return true }
        if let group = task.groupTitle, !group.isEmpty && pinyinMatcher(group, token) { return true }
        if task.bvid.localizedCaseInsensitiveContains(token) { return true }
        if task.qualityDesc.localizedCaseInsensitiveContains(token) { return true }
        if task.isAudioOnly && (pinyinMatcher("音频", token) || "audio".localizedCaseInsensitiveContains(token)) { return true }
        return false
    }
}

func filterAndSortDownloadTasks(tasks: [DownloadQueryTask], query: String, sortOrder: DownloadListSortOrder, pinyinMatcher: (String, String) -> Bool = { src, tok in src.localizedCaseInsensitiveContains(tok) }) -> [DownloadQueryTask] {
    let filtered = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? tasks : tasks.filter { matchesDownloadTaskQuery($0, query: query, pinyinMatcher: pinyinMatcher) }
    if filtered.count <= 1 { return filtered }
    return filtered.sorted { a, b in
        switch sortOrder {
        case .recentFirst:
            if a.createdAt != b.createdAt { return a.createdAt > b.createdAt }
            if a.episodeSortIndex != b.episodeSortIndex { return a.episodeSortIndex < b.episodeSortIndex }
            return a.id < b.id
        case .oldestFirst:
            if a.createdAt != b.createdAt { return a.createdAt < b.createdAt }
            if a.episodeSortIndex != b.episodeSortIndex { return a.episodeSortIndex < b.episodeSortIndex }
            return a.id < b.id
        case .sizeDesc:
            let sa = resolveDownloadTaskSortSizeBytes(a), sb = resolveDownloadTaskSortSizeBytes(b)
            if sa != sb { return sa > sb }
            if a.createdAt != b.createdAt { return a.createdAt > b.createdAt }
            return a.id < b.id
        case .durationDesc:
            if a.duration != b.duration { return a.duration > b.duration }
            if a.createdAt != b.createdAt { return a.createdAt > b.createdAt }
            return a.id < b.id
        case .titleAsc:
            let order = a.title.trimmingCharacters(in: .whitespacesAndNewlines).compare(b.title.trimmingCharacters(in: .whitespacesAndNewlines), options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "zh_CN"))
            if order != .orderedSame { return order == .orderedAscending }
            if a.episodeSortIndex != b.episodeSortIndex { return a.episodeSortIndex < b.episodeSortIndex }
            if a.createdAt != b.createdAt { return a.createdAt > b.createdAt }
            return a.id < b.id
        case .statusFirst:
            let ra = resolveDownloadStatusSortRank(a.status), rb = resolveDownloadStatusSortRank(b.status)
            if ra != rb { return ra < rb }
            if a.createdAt != b.createdAt { return a.createdAt > b.createdAt }
            if a.episodeSortIndex != b.episodeSortIndex { return a.episodeSortIndex < b.episodeSortIndex }
            return a.id < b.id
        }
    }
}

func filterDownloadTasksByMode(_ tasks: [DownloadQueryTask], mode: DownloadListFilterMode) -> [DownloadQueryTask] {
    switch mode {
    case .all: return tasks
    case .inProgress: return tasks.filter { ["DOWNLOADING", "MERGING", "QUEUED", "PENDING", "PAUSED"].contains($0.status.uppercased()) }
    case .completed: return tasks.filter { $0.status.uppercased() == "COMPLETED" }
    case .groups: return tasks.filter { !($0.groupKey ?? "").isEmpty || !$0.bvid.isEmpty }
    case .audioOnly: return tasks.filter { $0.isAudioOnly }
    }
}

func resolveDownloadGroupBucketKey(_ task: DownloadQueryTask) -> String? {
    let explicit = task.groupKey?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    var base: String
    if !explicit.isEmpty { base = explicit }
    else {
        let bvid = task.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if bvid.isEmpty { return nil }
        base = "bvid:" + bvid
    }
    if task.isAudioOnly && !base.hasSuffix(":audio") && !base.hasPrefix("bangumi-audio:") { return base + ":audio" }
    return base
}

func resolveMultiPartGroupTitle(_ tasks: [DownloadQueryTask]) -> String {
    if let explicit = tasks.compactMap({ $0.groupTitle?.trimmingCharacters(in: .whitespacesAndNewlines) }).first(where: { !$0.isEmpty }) { return explicit }
    if let first = tasks.first {
        if !first.ownerName.isEmpty { return first.ownerName + " 的合集" }
        if !first.title.isEmpty { return first.title }
    }
    return "合集"
}

enum DownloadListEntry: Equatable {
    case single(DownloadQueryTask)
    case multiPartGroup(bvid: String, groupTitle: String, tasks: [DownloadQueryTask], groupKey: String, isCollectionGroup: Bool, groupTypeBadge: String)

    var key: String {
        switch self {
        case .single(let task): return task.id
        case .multiPartGroup(_, _, _, let groupKey, _, _): return "group_\(groupKey)"
        }
    }

    var tasks: [DownloadQueryTask] {
        switch self {
        case .single(let task): return [task]
        case .multiPartGroup(_, _, let tasks, _, _, _): return tasks
        }
    }
}

/// 将排序后的任务按分组桶聚合；单任务保持 Single，组内首任务作为 primaryTask。
func resolveDownloadListEntries(sortedTasks: [DownloadQueryTask]) -> [DownloadListEntry] {
    var groups: [String: [DownloadQueryTask]] = [:]
    var order: [String] = []
    var singles: [String: DownloadQueryTask] = [:]
    for task in sortedTasks {
        guard let bucket = resolveDownloadGroupBucketKey(task) else {
            singles[task.id] = task
            if !order.contains("single:" + task.id) { order.append("single:" + task.id) }
            continue
        }
        if groups[bucket] == nil { order.append("group:" + bucket); groups[bucket] = [] }
        groups[bucket]?.append(task)
    }
    return order.map { key in
        if key.hasPrefix("single:") {
            let id = String(key.dropFirst(7))
            return .single(singles[id]!)
        }
        let bucket = String(key.dropFirst(6))
        let tasks = groups[bucket] ?? []
        let isMulti = tasks.count > 1
        if !isMulti, let task = tasks.first { return .single(task) }
        return .multiPartGroup(bvid: tasks.first?.bvid ?? "", groupTitle: resolveMultiPartGroupTitle(tasks), tasks: tasks, groupKey: bucket, isCollectionGroup: tasks.first?.isCollectionResource ?? false, groupTypeBadge: tasks.first?.isAudioOnly == true ? "音频" : "分P")
    }
}