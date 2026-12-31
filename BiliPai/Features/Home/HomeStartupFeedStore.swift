import Foundation

/// 上游 HomeStartupFeedStore.kt 的 Swift 对照：最近一次推荐首屏快照 JSON 持久化（12 卡/24 小时 TTL）。
struct HomeStartupFeedKey: Codable, Equatable {
    var accountMid: Int64? = nil
    var category: String = ""
    var popularSubCategory: String? = nil
}

struct HomeStartupFeedItem: Codable, Equatable {
    var bvid: String = ""
    var title: String = ""
    var pic: String = ""
    var cid: Int64? = nil
}

private struct HomeStartupFeedSnapshot: Codable {
    let key: HomeStartupFeedKey
    let savedAtMs: Int64
    let videos: [HomeStartupFeedItem]
}

enum HomeStartupFeedStore {
    static let maxCards = 12
    static let maxAgeMs: Int64 = 24 * 60 * 60 * 1000

    private static func nowMs() -> Int64 { Int64(Date().timeIntervalSince1970 * 1000) }

    static func read(fileURL: URL, key: HomeStartupFeedKey, nowMs: Int64? = nil) -> [HomeStartupFeedItem] {
        guard let data = try? Data(contentsOf: fileURL), let snapshot = try? JSONDecoder().decode(HomeStartupFeedSnapshot.self, from: data) else { return [] }
        let age = (nowMs ?? self.nowMs()) - snapshot.savedAtMs
        if snapshot.key == key && age >= 0 && age <= maxAgeMs { return snapshot.videos }
        return []
    }

    static func save(fileURL: URL, key: HomeStartupFeedKey, videos: [HomeStartupFeedItem], nowMs: Int64? = nil, isCurrent: () -> Bool = { true }) {
        let cards = Array(videos.prefix(maxCards))
        let snapshot = HomeStartupFeedSnapshot(key: key, savedAtMs: nowMs ?? self.nowMs(), videos: cards)
        if !isCurrent() { return }
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}