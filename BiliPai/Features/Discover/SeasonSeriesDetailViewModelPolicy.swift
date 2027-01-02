import Foundation

/// 上游 space/SeasonSeriesDetailViewModel.kt 的 Swift 对照：合集/系列详情（4 类收藏类型判定、随机全部收藏、合集分组键 collection:type:id、批量下载与复制/管理权限门控）。
struct SeasonSeriesDetailSpec: Equatable {
    var type: String
    var id: Int64
    var mid: Int64
    var ownerMid: Int64
    var isFavoriteDetail: Bool
    var isRandomAllFavorite: Bool
    var isSeasonCollectionDetail: Bool
    var collectionGroupKey: String
    var canBatchDownloadCollection: Bool
    var canCopyFavoriteResources: Bool
    var canManageFavoriteResources: Bool
    var favoriteOrderFolderId: Int64
}

func resolveSeasonSeriesDetailSpec(type: String, id: Int64, mid: Int64, ownerMid: Int64, pageTitle: String, currentMid: Int64, knownTypes: Set<String>, canCopy: Bool, canManage: Bool) -> SeasonSeriesDetailSpec {
    let favoriteTypes: Set<String> = ["favorite", "favorite_season", "favorite_random_all"]
    let seasonTypes: Set<String> = ["season", "favorite_season"]
    let isFavorite = favoriteTypes.contains(type)
    let isRandomAll = type == "favorite_random_all"
    let isSeason = seasonTypes.contains(type)
    let key = "collection:\(type.isEmpty ? "list" : type):\(id)"
    return SeasonSeriesDetailSpec(type: type, id: id, mid: mid, ownerMid: ownerMid, isFavoriteDetail: isFavorite, isRandomAllFavorite: isRandomAll, isSeasonCollectionDetail: isSeason, collectionGroupKey: key, canBatchDownloadCollection: id > 0 && knownTypes.contains(type), canCopyFavoriteResources: id > 0 && mid > 0 && mid == currentMid && canCopy, canManageFavoriteResources: id > 0 && currentMid == ownerMid && canManage, favoriteOrderFolderId: id)
}

func formatSeasonCollectionGroupTitle(_ pageTitle: String) -> String { pageTitle.trimmingCharacters(in: .whitespacesAndNewlines) }