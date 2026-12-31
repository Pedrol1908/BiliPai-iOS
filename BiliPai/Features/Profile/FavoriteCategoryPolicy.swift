import Foundation

/// 上游 FavoriteCategoryPolicy.kt 的 Swift 对照：收藏分区列数/批量选择/原生页面/搜索范围与卡片形态。
enum FavoriteSection: Equatable {
    case video, bangumi, cinema, article, topic, course, note
}

enum FavoriteSearchScope: Equatable {
    case currentFolder, allVideoFolders
}

enum CommonListVideoCardVariant: Equatable {
    case favoritePersonal, favoriteSearchResult, `default`
}

enum FavoriteCategoryPolicy {
    static func resolveFavoriteCategoryColumnCount(section: FavoriteSection, availableWidthDp: Float) -> Int {
        switch section {
        case .bangumi, .cinema:
            return max(Int(availableWidthDp / 180), 2)
        default:
            return resolvePersonalListColumnCount(availableWidthDp: availableWidthDp)
        }
    }

    static func supportsFavoriteCategoryBatchSelection(section: FavoriteSection) -> Bool {
        section == .bangumi || section == .cinema || section == .note
    }

    static func opensFavoriteCategoryInNativeScreen(section: FavoriteSection) -> Bool {
        switch section {
        case .video, .bangumi, .cinema, .article, .topic, .course: return true
        case .note: return false
        }
    }

    static func resolveFavoriteSearchApiType(scope: FavoriteSearchScope) -> Int {
        scope == .currentFolder ? 0 : 1
    }

    static func supportsFavoriteVideoSearch(favoriteViewModelAvailable: Bool, isSubscribedBrowse: Bool, favoriteSection: FavoriteSection) -> Bool {
        favoriteViewModelAvailable && !isSubscribedBrowse && favoriteSection == .video
    }

    static func shouldRunFavoriteVideoSearch(favoriteViewModelAvailable: Bool, isSubscribedBrowse: Bool, favoriteSection: FavoriteSection, searchQuery: String) -> Bool {
        supportsFavoriteVideoSearch(favoriteViewModelAvailable: favoriteViewModelAvailable, isSubscribedBrowse: isSubscribedBrowse, favoriteSection: favoriteSection) && !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func resolveFavoriteVideoSearchScope(isSearchDestination: Bool, selectedScope: FavoriteSearchScope) -> FavoriteSearchScope {
        isSearchDestination ? selectedScope : .allVideoFolders
    }

    static func resolveCommonListVideoCardVariant(isFavoritePersonalList: Bool, useSearchResultCard: Bool) -> CommonListVideoCardVariant {
        if isFavoritePersonalList && useSearchResultCard { return .favoriteSearchResult }
        if isFavoritePersonalList { return .favoritePersonal }
        return .default
    }
}