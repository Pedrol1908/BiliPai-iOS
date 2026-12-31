import Foundation

/// 上游 HistoryMemoryPolicy.kt 的 Swift 对照：那年今日/久违重温拾遗记录选择与封面归一化。
enum HistoryMemoryKind: Equatable {
    case onThisDay, rewatchGem
}

struct HistoryMemoryPick: Equatable {
    let kind: HistoryMemoryKind
    let badgeText: String
    let subtitle: String
    let bvid: String
    let cid: Int64
    let title: String
    let coverUrl: String
    let upName: String
    let durationSec: Int
    let viewAtSec: Int64
}

struct HistoryMemoryHistory: Equatable {
    var bvid: String? = nil
    var cid: Int64? = nil
    var business: String? = nil
}

struct HistoryMemoryDataItem: Equatable {
    var history: HistoryMemoryHistory? = nil
    var view_at: Int64 = 0
    var progress: Int = 0
    var duration: Int = 0
    var title: String = ""
    var cover: String = ""
    var covers: [String] = []
    var author_name: String = ""
}

enum HistoryMemoryPolicy {
    private static func normalizeCover(_ raw: String) -> String {
        if raw.hasPrefix("//") { return "https:" + raw }
        if raw.hasPrefix("http://") { return "https://" + raw.dropFirst("http://".count) }
        return raw
    }

    private static func toPick(_ item: HistoryMemoryDataItem, kind: HistoryMemoryKind, badgeText: String, subtitle: String) -> HistoryMemoryPick {
        let rawCover = item.cover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? (item.covers.first ?? "") : item.cover
        let title = item.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "未命名视频" : item.title
        return HistoryMemoryPick(kind: kind, badgeText: badgeText, subtitle: subtitle, bvid: item.history?.bvid ?? "", cid: item.history?.cid ?? 0, title: title, coverUrl: normalizeCover(rawCover), upName: item.author_name, durationSec: max(item.duration, 0), viewAtSec: item.view_at)
    }

    static func pickHistoryMemoryFromData(items: [HistoryMemoryDataItem], nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), zone: TimeZone = .current) -> HistoryMemoryPick? {
        if items.isEmpty { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let nowDate = Date(timeIntervalSince1970: Double(nowMs) / 1000)
        let today = calendar.dateComponents([.year, .month, .day], from: nowDate)
        let todayYear = today.year ?? 0
        let todayMonth = today.month ?? 0
        let todayDay = today.day ?? 0
        let playableVideos = items.filter { item in
            let bvid = item.history?.bvid ?? ""
            let business = (item.history?.business ?? "").lowercased()
            return !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && item.view_at > 0 && (business == "archive" || business == "pgc" || business == "cheese")
        }
        if playableVideos.isEmpty { return nil }

        var onThisDayCandidates: [(Int, HistoryMemoryDataItem)] = []
        for item in playableVideos {
            let date = calendar.dateComponents([.year, .month, .day], from: Date(timeIntervalSince1970: Double(item.view_at)))
            let yearsAgo = todayYear - (date.year ?? 0)
            if yearsAgo >= 1 && date.month == todayMonth && date.day == todayDay {
                onThisDayCandidates.append((yearsAgo, item))
            }
        }
        onThisDayCandidates.sort { lhs, rhs in
            let lCompleted = lhs.1.progress == -1
            let rCompleted = rhs.1.progress == -1
            if lCompleted != rCompleted { return lCompleted && !rCompleted }
            return lhs.0 < rhs.0
        }
        if let picked = onThisDayCandidates.first {
            let yearsAgo = picked.0
            let item = picked.1
            let subtitle = item.progress == -1 ? "那年今天完整看完了这部视频" : "那年今天曾点开过这部视频"
            return toPick(item, kind: .onThisDay, badgeText: String(yearsAgo) + " 年前的今天", subtitle: subtitle)
        }

        var rewatchPool: [(Int64, HistoryMemoryDataItem)] = []
        for item in playableVideos {
            let viewDate = Date(timeIntervalSince1970: Double(item.view_at))
            let startOfView = calendar.startOfDay(for: viewDate)
            let startOfToday = calendar.startOfDay(for: nowDate)
            let daysAgo = Int64(calendar.dateComponents([.day], from: startOfView, to: startOfToday).day ?? 0)
            let completedOrDeep = item.progress == -1 || (item.duration > 0 && Float(item.progress) / Float(item.duration) >= 0.6)
            if daysAgo >= 14 && completedOrDeep { rewatchPool.append((daysAgo, item)) }
        }
        if rewatchPool.isEmpty { return nil }
        let epochDay = Int64(floor(nowDate.timeIntervalSince1970 / 86400))
        let stableIndex = Int(((epochDay % Int64(rewatchPool.count)) + Int64(rewatchPool.count)) % Int64(rewatchPool.count))
        let picked = rewatchPool[stableIndex]
        let daysAgo = picked.0
        let timeHint: String
        if daysAgo >= 365 { timeHint = String(daysAgo / 365) + " 年多前完整看过" }
        else if daysAgo >= 30 { timeHint = String(daysAgo / 30) + " 个月前完整看过" }
        else { timeHint = String(daysAgo) + " 天前完整看过" }
        return toPick(picked.1, kind: .rewatchGem, badgeText: "往日重温", subtitle: timeHint)
    }
}