import Foundation

/// 上游 CompletionKeepsakePolicy.kt 的 Swift 对照：完结纪念提示生成、筛选与按月份分组。
enum CompletionKeepsakeKind: String, CaseIterable, Codable, Equatable {
    case bangumi, collection, multiPart
    var badgeLabel: String {
        switch self { case .bangumi: return "追番完结"; case .collection: return "合集完结"; case .multiPart: return "全集看完" }
    }
}

struct CompletionKeepsakePrompt: Equatable {
    let id: String
    let kind: CompletionKeepsakeKind
    let title: String
    let episodeCount: Int
    let coverUrl: String
    var bvid: String = ""
    var seasonId: Int64 = 0
}

struct CompletionKeepsakeRecord: Codable, Equatable {
    let id: String
    let kind: CompletionKeepsakeKind
    let title: String
    let episodeCount: Int
    let coverUrl: String
    var reflection: String = ""
    let completedAtMs: Int64
    var bvid: String = ""
    var seasonId: Int64 = 0
}

struct CompletionKeepsakeMonthGroup: Equatable {
    let monthKey: String
    let monthLabel: String
    let records: [CompletionKeepsakeRecord]
}

enum CompletionKeepsakePolicy {
    private static func normalizeKeepsakeCover(_ raw: String) -> String {
        if raw.hasPrefix("//") { return "https:" + raw }
        if raw.hasPrefix("http://") { return "https://" + raw.dropFirst("http://".count) }
        return raw
    }

    static func shouldAttemptCompletionKeepsakePrompt(promptEnabled: Bool, prompt: CompletionKeepsakePrompt?) -> Bool {
        promptEnabled && prompt != nil
    }

    static func resolveBangumiCompletionKeepsake(seasonId: Int64, title: String, coverUrl: String, episodeCount: Int, currentEpisodeIndex: Int) -> CompletionKeepsakePrompt? {
        if seasonId <= 0 || episodeCount < 2 { return nil }
        if currentEpisodeIndex != episodeCount - 1 { return nil }
        let resolvedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "番剧" : title
        return CompletionKeepsakePrompt(id: "bangumi:" + String(seasonId), kind: .bangumi, title: resolvedTitle, episodeCount: episodeCount, coverUrl: normalizeKeepsakeCover(coverUrl), seasonId: seasonId)
    }

    static func resolveVideoSeriesCompletionKeepsake(bvid: String, title: String, coverUrl: String, cid: Int64, pageCids: [Int64], seasonId: Int64? = nil, seasonTitle: String? = nil, seasonEpisodeBvids: [String] = []) -> CompletionKeepsakePrompt? {
        let cleanBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanBvid.isEmpty { return nil }
        if let seasonId = seasonId, seasonId > 0, seasonEpisodeBvids.count >= 2, seasonEpisodeBvids.last == bvid {
            let resolvedTitle: String
            if let seasonTitle = seasonTitle, !seasonTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { resolvedTitle = seasonTitle }
            else if !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { resolvedTitle = title }
            else { resolvedTitle = "视频合集" }
            return CompletionKeepsakePrompt(id: "collection:" + String(seasonId), kind: .collection, title: resolvedTitle, episodeCount: seasonEpisodeBvids.count, coverUrl: normalizeKeepsakeCover(coverUrl), bvid: bvid, seasonId: seasonId)
        }
        if pageCids.count >= 2 && cid > 0 && pageCids.last == cid {
            let resolvedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "多P视频" : title
            return CompletionKeepsakePrompt(id: "multipart:" + bvid, kind: .multiPart, title: resolvedTitle, episodeCount: pageCids.count, coverUrl: normalizeKeepsakeCover(coverUrl), bvid: bvid)
        }
        return nil
    }

    static func filterCompletionKeepsakes(records: [CompletionKeepsakeRecord], kindFilter: CompletionKeepsakeKind? = nil, query: String = "") -> [CompletionKeepsakeRecord] {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return records.filter { record in
            let kindMatched = kindFilter == nil || record.kind == kindFilter
            let queryMatched = normalizedQuery.isEmpty || record.title.lowercased().contains(normalizedQuery) || record.reflection.lowercased().contains(normalizedQuery)
            return kindMatched && queryMatched
        }
    }

    static func groupCompletionKeepsakesByMonth(records: [CompletionKeepsakeRecord], zoneId: TimeZone = .current) -> [CompletionKeepsakeMonthGroup] {
        if records.isEmpty { return [] }
        let keyFormatter = DateFormatter()
        keyFormatter.calendar = Calendar(identifier: .gregorian)
        keyFormatter.locale = Locale(identifier: "en_US_POSIX")
        keyFormatter.timeZone = zoneId
        keyFormatter.dateFormat = "yyyy-MM"
        let labelFormatter = DateFormatter()
        labelFormatter.calendar = Calendar(identifier: .gregorian)
        labelFormatter.locale = Locale.current
        labelFormatter.timeZone = zoneId
        labelFormatter.dateFormat = "yyyy年M月"
        var order: [String] = []
        var grouped: [String: [CompletionKeepsakeRecord]] = [:]
        var labels: [String: String] = [:]
        for record in records.sorted(by: { $0.completedAtMs > $1.completedAtMs }) {
            let date = Date(timeIntervalSince1970: Double(record.completedAtMs) / 1000)
            let key = keyFormatter.string(from: date)
            if grouped[key] == nil { order.append(key); labels[key] = labelFormatter.string(from: date) }
            grouped[key, default: []].append(record)
        }
        return order.map { key in CompletionKeepsakeMonthGroup(monthKey: key, monthLabel: labels[key] ?? key, records: grouped[key] ?? []) }
    }
}