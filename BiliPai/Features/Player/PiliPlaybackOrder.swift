import Foundation

/// 上游 PiliPlaybackOrder.kt 的 Swift 对照：合集/视频按发布顺序排序与反向播放状态（最近 128 条）。
struct PlaybackEpisode: Equatable {
    let bvid: String
    var pubdate: Int64? = nil
    var ctime: Int64? = nil
    var publishTimestamp: Int64? {
        if let pubdate, pubdate > 0 { return pubdate }
        if let ctime, ctime > 0 { return ctime }
        return nil
    }
}

enum PiliPlaybackOrdering {
    static func inPublishOrder(_ episodes: [PlaybackEpisode]) -> [PlaybackEpisode] {
        episodes.enumerated().sorted { lhs, rhs in
            let left = lhs.element.publishTimestamp ?? Int64.max
            let right = rhs.element.publishTimestamp ?? Int64.max
            if left != right { return left < right }
            return lhs.offset < rhs.offset
        }.map { $0.element }
    }

    static func episodesInPublishOrder(sections: [[PlaybackEpisode]]) -> [PlaybackEpisode] {
        inPublishOrder(sections.flatMap { $0 })
    }
}

final class PiliPlaybackOrder {
    static let shared = PiliPlaybackOrder()
    private let lock = NSLock()
    private var reversed: [String: Bool] = [:]
    private var order: [String] = []
    private let maxEntries = 128
    private init() {}

    private func key(seasonId: Int64, bvid: String) -> String { seasonId > 0 ? "season:\(seasonId)" : "video:\(bvid)" }

    func setReversed(seasonId: Int64, bvid: String, value: Bool) {
        lock.lock(); defer { lock.unlock() }
        let targetKey = key(seasonId: seasonId, bvid: bvid)
        if value { reversed[targetKey] = true } else { reversed.removeValue(forKey: targetKey) }
        order.removeAll { $0 == targetKey }
        if value { order.append(targetKey) }
        while order.count > maxEntries { let oldest = order.removeFirst(); reversed.removeValue(forKey: oldest) }
    }

    func pageStep(bvid: String) -> Int { step(seasonId: 0, bvid: bvid) }
    func seasonStep(seasonId: Int64, bvid: String) -> Int { step(seasonId: seasonId, bvid: bvid) }

    private func step(seasonId: Int64, bvid: String) -> Int {
        lock.lock(); defer { lock.unlock() }
        return reversed[key(seasonId: seasonId, bvid: bvid)] == true ? -1 : 1
    }
}