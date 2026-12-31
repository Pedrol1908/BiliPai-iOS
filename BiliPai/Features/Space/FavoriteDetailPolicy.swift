import Foundation

/// 上游 FavoriteDetailPolicy.kt 的 Swift 对照：收藏夹详情排序与最后服务器页数。
enum FavoriteDetailSortOrder: String, CaseIterable, Identifiable {
    case newestFirst = "NEWEST_FIRST"
    case oldestFirst = "OLDEST_FIRST"
    case mostPlayed = "MOST_PLAYED"
    case latestPublished = "LATEST_PUBLISHED"
    case random = "RANDOM"

    var id: String { rawValue }
    var label: String {
        switch self {
        case .newestFirst: return "最近收藏"
        case .oldestFirst: return "最早收藏"
        case .mostPlayed: return "最多播放"
        case .latestPublished: return "最近投稿"
        case .random: return "随机漫游"
        }
    }
    var serverOrder: String { self == .mostPlayed ? "view" : (self == .latestPublished ? "pubtime" : "mtime") }

    static func fromStorageKey(_ raw: String?) -> FavoriteDetailSortOrder {
        guard let raw, let value = FavoriteDetailSortOrder(rawValue: raw) else { return .newestFirst }
        return value
    }
}

enum FavoriteDetailPolicy {
    static func favoriteLastServerPage(resourceCount: Int) -> Int {
        max(Int((Int64(max(resourceCount, 0)) + 19) / 20), 1)
    }
}