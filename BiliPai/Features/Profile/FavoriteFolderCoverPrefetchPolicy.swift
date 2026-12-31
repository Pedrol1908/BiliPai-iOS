import Foundation

/// 上游 FavoriteFolderCoverPrefetchPolicy.kt 的 Swift 对照：收藏夹补封面目标筛选与预取前缀终点。
struct FavoriteFolderCoverTarget: Equatable {
    let mediaId: Int64
    let mediaCount: Int
}

let FAVORITE_FOLDER_COVER_INITIAL_WINDOW = 8
let FAVORITE_FOLDER_COVER_PREFETCH_DISTANCE = 4
let FAVORITE_FOLDER_COVER_CONCURRENCY = 2

enum FavoriteFolderCoverPrefetchPolicy {
    static func resolveFavoriteFolderCoverFetchTargets(folders: [FavoriteFolderInfo], alreadyResolved: Set<Int64>) -> [FavoriteFolderCoverTarget] {
        if folders.isEmpty { return [] }
        var seen = Set<Int64>()
        var result: [FavoriteFolderCoverTarget] = []
        for folder in folders {
            let mediaId = resolveFavoriteFolderMediaId(folder)
            if mediaId <= 0 { continue }
            if !seen.insert(mediaId).inserted { continue }
            if !folder.cover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            if folder.media_count <= 0 { continue }
            if alreadyResolved.contains(mediaId) { continue }
            result.append(FavoriteFolderCoverTarget(mediaId: mediaId, mediaCount: folder.media_count))
        }
        return result
    }

    static func resolveFavoriteFolderCoverPrefetchEnd(folderCount: Int, lastVisibleIndex: Int, prefetchDistance: Int = FAVORITE_FOLDER_COVER_PREFETCH_DISTANCE) -> Int {
        if folderCount <= 0 || lastVisibleIndex < 0 { return -1 }
        return min(max(lastVisibleIndex + max(0, prefetchDistance), 0), folderCount - 1)
    }
}