import Foundation

/// 上游 HomeCategoryContentState.kt 的 Swift 对照：首页分类/热门子分类内容缓存、镜像同步与当前内容投影。
struct HomeCategoryContent: Equatable {
    var videos: [String] = []
    var liveRooms: [String] = []
    var followedLiveRooms: [String] = []
    var isLoading: Bool = false
    var error: String? = nil
}

struct HomeContentUiState: Equatable {
    var currentCategory: HomeCategory = .recommend
    var displayedTabEntry: HomePagerTabEntry? = nil
    var popularSubCategory: PopularSubCategory = .all
    var categoryStates: [String: HomeCategoryContent] = [:]
    var popularCategoryStates: [String: HomeCategoryContent] = [:]
    var videos: [String] = []
    var liveRooms: [String] = []
    var followedLiveRooms: [String] = []
    var isLoading: Bool = false
    var error: String? = nil
}

enum HomeCategoryContentStatePolicy {
    static func homeCategoryContent(_ state: HomeContentUiState, category: HomeCategory, subCategory: PopularSubCategory? = nil) -> HomeCategoryContent {
        if category == .popular {
            let sub = subCategory ?? state.popularSubCategory
            return state.popularCategoryStates[sub.rawValue] ?? HomeCategoryContent()
        }
        return state.categoryStates[category.rawValue] ?? HomeCategoryContent()
    }

    private static func projectCurrentHomeContent(_ state: HomeContentUiState) -> HomeContentUiState {
        let content = homeCategoryContent(state, category: state.currentCategory)
        var updated = state
        updated.videos = content.videos
        updated.liveRooms = content.liveRooms
        updated.followedLiveRooms = content.followedLiveRooms
        updated.isLoading = content.isLoading
        updated.error = content.error
        return updated
    }

    static func selectHomeCategory(_ state: HomeContentUiState, category: HomeCategory) -> HomeContentUiState {
        var selected = state
        selected.currentCategory = category
        selected.displayedTabEntry = .category(category)
        if category == .popular { return selectHomePopularSubCategory(selected, subCategory: selected.popularSubCategory) }
        return projectCurrentHomeContent(selected)
    }

    static func selectHomePopularSubCategory(_ state: HomeContentUiState, subCategory: PopularSubCategory) -> HomeContentUiState {
        var selected = state
        selected.popularSubCategory = subCategory
        selected.categoryStates[HomeCategory.popular.rawValue] = homeCategoryContent(state, category: .popular, subCategory: subCategory)
        if selected.currentCategory == .popular { return projectCurrentHomeContent(selected) }
        return selected
    }

    static func updateHomePopularContent(_ state: HomeContentUiState, subCategory: PopularSubCategory, transform: (HomeCategoryContent) -> HomeCategoryContent) -> HomeContentUiState {
        let content = transform(homeCategoryContent(state, category: .popular, subCategory: subCategory))
        var updated = state
        updated.popularCategoryStates[subCategory.rawValue] = content
        if subCategory != state.popularSubCategory { return updated }
        updated.categoryStates[HomeCategory.popular.rawValue] = content
        return updated.currentCategory == .popular ? projectCurrentHomeContent(updated) : updated
    }

    static func updateHomeCategoryContent(_ state: HomeContentUiState, category: HomeCategory, transform: (HomeCategoryContent) -> HomeCategoryContent) -> HomeContentUiState {
        if category == .popular { return updateHomePopularContent(state, subCategory: state.popularSubCategory, transform: transform) }
        var updated = state
        updated.categoryStates[category.rawValue] = transform(homeCategoryContent(state, category: category))
        return updated.currentCategory == category ? projectCurrentHomeContent(updated) : updated
    }

    static func mapHomeCategoryContent(_ state: HomeContentUiState, transform: (HomeCategory, PopularSubCategory?, HomeCategoryContent) -> HomeCategoryContent) -> HomeContentUiState {
        var categories: [String: HomeCategoryContent] = [:]
        for (key, content) in state.categoryStates where key != HomeCategory.popular.rawValue {
            if let category = HomeCategory(rawValue: key) { categories[key] = transform(category, nil, content) }
        }
        var popular: [String: HomeCategoryContent] = [:]
        for (key, content) in state.popularCategoryStates {
            if let sub = PopularSubCategory(rawValue: key) { popular[key] = transform(.popular, sub, content) }
        }
        categories[HomeCategory.popular.rawValue] = popular[state.popularSubCategory.rawValue] ?? HomeCategoryContent()
        var updated = state
        updated.categoryStates = categories
        updated.popularCategoryStates = popular
        return projectCurrentHomeContent(updated)
    }
}