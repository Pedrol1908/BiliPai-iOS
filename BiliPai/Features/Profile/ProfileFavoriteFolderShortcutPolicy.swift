import Foundation

/// 上游 ProfileFavoriteFolderShortcutPolicy.kt 的 Swift 对照：个人空间收藏夹快捷入口筛选/去重/上限。
struct ProfileFavoriteFolderShortcut: Equatable {
    let mediaId: Int64
    let ownerMid: Int64
    let title: String
    let mediaCount: Int
    let isSubscribed: Bool
}

enum ProfileFavoriteFolderShortcutPolicy {
    static func resolveProfileFavoriteFolderShortcuts(folders: [FavoriteFolderInfo], ownerMid: Int64, maxCount: Int = 4) -> [ProfileFavoriteFolderShortcut] {
        if maxCount <= 0 { return [] }
        var seenMediaIds = Set<Int64>()
        var result: [ProfileFavoriteFolderShortcut] = []
        for folder in folders {
            let mediaId = resolveFavoriteFolderMediaId(folder)
            let title = folder.title.trimmingCharacters(in: .whitespacesAndNewlines)
            if mediaId <= 0 || title.isEmpty || folder.media_count <= 0 { continue }
            let resolvedOwnerMid = folder.mid > 0 ? folder.mid : ownerMid
            let shortcut = ProfileFavoriteFolderShortcut(mediaId: mediaId, ownerMid: resolvedOwnerMid, title: title, mediaCount: folder.media_count, isSubscribed: folder.source == .subscribed)
            if seenMediaIds.insert(mediaId).inserted {
                result.append(shortcut)
                if result.count >= maxCount { break }
            }
        }
        return result
    }
}