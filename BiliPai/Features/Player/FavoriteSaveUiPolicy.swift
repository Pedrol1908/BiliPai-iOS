import Foundation

/// 上游 FavoriteSaveUiPolicy.kt 的 Swift 对照：收藏夹选择变化后的收藏状态与计数。
struct FavoriteSaveUiState: Equatable {
    let isFavorited: Bool
    let favoriteCount: Int
    let membershipChanged: Bool
}

enum FavoriteSaveUiPolicy {
    static func resolveFavoriteSaveUiState(originalFolderIds: Set<Int64>, selectedFolderIds: Set<Int64>, currentFavoriteCount: Int) -> FavoriteSaveUiState {
        let wasFavorited = !originalFolderIds.isEmpty
        let isFavorited = !selectedFolderIds.isEmpty
        let membershipChanged = wasFavorited != isFavorited
        let favoriteCount: Int
        if !wasFavorited && isFavorited { favoriteCount = currentFavoriteCount + 1 }
        else if wasFavorited && !isFavorited { favoriteCount = max(currentFavoriteCount - 1, 0) }
        else { favoriteCount = currentFavoriteCount }
        return FavoriteSaveUiState(isFavorited: isFavorited, favoriteCount: favoriteCount, membershipChanged: membershipChanged)
    }
}