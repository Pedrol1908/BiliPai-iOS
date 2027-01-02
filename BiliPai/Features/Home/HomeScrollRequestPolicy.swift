import Foundation

/// 上游 HomeScrollRequestPolicy.kt 的 Swift 对照：回顶请求归属当前顶栏页/热门子分类/导航代次。
enum PopularSubCategory: String, Equatable {
    case all, comprehensive, game, knowledge, tech, music, dance, film, life, fashion, food, animal, car, sports, animation, other, ranking, weekly, precious
}

struct HomeScrollRequestIdentity: Equatable {
    var entry: HomeTopTabEntry?
    var popularSubCategory: PopularSubCategory?
    var navigationRevision: Int64
}

enum HomeScrollRequestPolicy {
    static func shouldApplyHomeScrollRequest(requested: HomeScrollRequestIdentity, current: HomeScrollRequestIdentity, isTopLevelActive: Bool, pagerScrolling: Bool) -> Bool {
        isTopLevelActive && !pagerScrolling && requested.entry != nil && requested == current
    }
}