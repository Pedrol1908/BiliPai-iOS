import Foundation

/// 上游 MealtimeGachaPolicy.kt 的 Swift 对照：下饭随机推荐时长筛选、会话抽取与口味文案。
enum MealtimeDurationFilter: Equatable, CaseIterable {
    case mealtime, quickBite, all
    var label: String {
        switch self { case .mealtime: return "下饭优选"; case .quickBite: return "短小精悍"; case .all: return "全部随缘" }
    }
    var rangeHint: String {
        switch self { case .mealtime: return "10–30 分钟"; case .quickBite: return "10 分钟内"; case .all: return "不限时长" }
    }
}

struct MealtimeGachaCandidate: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var coverUrl: String = ""
    var upName: String = ""
    var durationSec: Int = 0
    var viewCount: Int64 = 0
    var isVertical: Bool = false
}

struct MealtimeGachaSession: Equatable {
    var current: MealtimeGachaCandidate? = nil
    var remainingQueue: [MealtimeGachaCandidate] = []
    var drawnCount: Int = 0
    var poolSize: Int = 0
}

struct MealtimeVideoItem: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var pic: String = ""
    var ownerName: String = ""
    var duration: Int = 0
    var viewCount: Int64 = 0
    var isVertical: Bool = false
}

enum MealtimeGachaPolicy {
    static func toMealtimeGachaCandidate(_ video: MealtimeVideoItem) -> MealtimeGachaCandidate? {
        let cleanBvid = video.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanBvid.isEmpty { return nil }
        var cover = video.pic
        if cover.hasPrefix("//") { cover = "https:" + cover }
        else if cover.hasPrefix("http://") { cover = "https://" + cover.dropFirst("http://".count) }
        let title = video.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "未命名视频" : video.title
        return MealtimeGachaCandidate(bvid: cleanBvid, cid: video.cid, title: title, coverUrl: cover, upName: video.ownerName, durationSec: max(video.duration, 0), viewCount: max(video.viewCount, 0), isVertical: video.isVertical)
    }

    static func filterMealtimeCandidates(_ candidates: [MealtimeGachaCandidate], filter: MealtimeDurationFilter) -> [MealtimeGachaCandidate] {
        var seen = Set<String>()
        let distinct = candidates.filter { seen.insert($0.bvid).inserted }
        switch filter {
        case .mealtime: return distinct.filter { (600...1800).contains($0.durationSec) }
        case .quickBite: return distinct.filter { $0.durationSec >= 1 && $0.durationSec < 600 }
        case .all: return distinct
        }
    }

    static func startMealtimeGachaSession(candidates: [MealtimeGachaCandidate], filter: MealtimeDurationFilter) -> MealtimeGachaSession {
        let pool = filterMealtimeCandidates(candidates, filter: filter)
        if pool.isEmpty { return MealtimeGachaSession() }
        let shuffled = pool.shuffled()
        return MealtimeGachaSession(current: shuffled.first, remainingQueue: Array(shuffled.dropFirst()), drawnCount: 1, poolSize: pool.count)
    }

    static func drawNextMealtimeCandidate(session: MealtimeGachaSession, allCandidates: [MealtimeGachaCandidate], filter: MealtimeDurationFilter) -> MealtimeGachaSession {
        let pool = filterMealtimeCandidates(allCandidates, filter: filter)
        if pool.isEmpty { return MealtimeGachaSession() }
        if !session.remainingQueue.isEmpty {
            var updated = session
            updated.current = session.remainingQueue.first
            updated.remainingQueue = Array(session.remainingQueue.dropFirst())
            updated.drawnCount = session.drawnCount + 1
            updated.poolSize = pool.count
            return updated
        }
        var reshuffled = pool.shuffled()
        if reshuffled.count > 1, let previousBvid = session.current?.bvid, reshuffled.first?.bvid == previousBvid {
            let first = reshuffled.removeFirst()
            reshuffled.append(first)
        }
        return MealtimeGachaSession(current: reshuffled.first, remainingQueue: Array(reshuffled.dropFirst()), drawnCount: 1, poolSize: pool.count)
    }

    static func resolveMealtimeGachaFlavorText(durationSec: Int) -> String {
        if (600...1800).contains(durationSec) { return "刚好配一顿饭的黄金片长" }
        if durationSec >= 1 && durationSec < 600 { return "轻巧爽口，几分钟就能看完" }
        if durationSec > 1800 { return "分量十足，适合泡杯茶慢慢看" }
        return "交给缘分，点开看看惊喜"
    }
}