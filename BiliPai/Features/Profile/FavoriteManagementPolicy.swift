import Foundation

/// 上游 FavoriteManagementPolicy.kt 的 Swift 对照：收藏夹私有位、管理权限、批量操作权限与分享文案。
enum FavoriteResourceOrder: String, CaseIterable {
    case favoriteTime = "mtime"
    case playCount = "view"
    case publishTime = "pubtime"

    var label: String {
        switch self {
        case .favoriteTime: return "收藏时间"
        case .playCount: return "播放量"
        case .publishTime: return "投稿时间"
        }
    }
}

enum FavFolderSource: Equatable {
    case owned, subscribed, other
}

struct FavoriteFolderInfo: Equatable {
    var id: Int64 = 0
    var mediaId: Int64 = 0
    var mid: Int64 = 0
    var upperMid: Int64 = 0
    var title: String = ""
    var attr: Int = 0
    var media_count: Int = 0
    var cover: String = ""
    var source: FavFolderSource = .other
}

func resolveFavoriteFolderMediaId(_ folder: FavoriteFolderInfo) -> Int64 {
    folder.mediaId > 0 ? folder.mediaId : folder.id
}

struct FavoriteFolderBatchPermissions: Equatable {
    let canDelete: Bool
    let canShare: Bool
    let canClean: Bool
}

enum FavoriteManagementPolicy {
    static func isFavoriteFolderPrivate(attr: Int) -> Bool {
        (attr & 1) != 0
    }

    static func canManageFavoriteFolder(folder: FavoriteFolderInfo, accountMid: Int64?) -> Bool {
        let ownerMid = folder.upperMid > 0 ? folder.upperMid : folder.mid
        guard let accountMid = accountMid, accountMid > 0 else { return false }
        return folder.source == .owned && ownerMid == accountMid && resolveFavoriteFolderMediaId(folder) > 0
    }

    static func favoriteFolderBatchPermissions(selected: [FavoriteFolderInfo], defaultMediaId: Int64?, accountMid: Int64?) -> FavoriteFolderBatchPermissions {
        let owned = !selected.isEmpty && selected.allSatisfy { canManageFavoriteFolder(folder: $0, accountMid: accountMid) }
        let canDelete = owned && selected.allSatisfy { resolveFavoriteFolderMediaId($0) != defaultMediaId }
        let canShare = owned && selected.allSatisfy { !isFavoriteFolderPrivate(attr: $0.attr) }
        return FavoriteFolderBatchPermissions(canDelete: canDelete, canShare: canShare, canClean: owned)
    }

    static func favoriteFolderShareText(folders: [FavoriteFolderInfo]) -> String {
        folders.map { folder in
            folder.title + "\nhttps://www.bilibili.com/medialist/detail/ml" + String(resolveFavoriteFolderMediaId(folder))
        }.joined(separator: "\n\n")
    }
}