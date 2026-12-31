import Foundation

/// 上游 PopularFeedPolicy.kt 的 Swift 对照：热门分区加载更多与每周必看期数。
enum HomePopularSubCategory: Equatable {
    case comprehensive, other
}

enum PopularFeedPolicy {
    static func supportsLoadMore(subCategory: HomePopularSubCategory) -> Bool {
        subCategory == .comprehensive
    }

    static func resolveWeeklyNumberForRequest(candidates: [Int]) -> Int {
        candidates.max() ?? 1
    }
}