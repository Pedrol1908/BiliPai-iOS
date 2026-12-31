import Foundation

/// 上游 HomeVideoClickRequest.kt 的 Swift 对照：首页视频点击请求模型与路由。
enum HomeVideoClickSource: Equatable { case grid, todayWatch, preview }

struct HomeVideoClickRequest: Equatable {
    var bvid: String
    var dynamicId: String = ""
    var cid: Int64 = 0
    var coverUrl: String = ""
    var isVerticalVideo: Bool = false
    var source: HomeVideoClickSource = .grid
    var sourceRoute: String? = nil
    var episodeId: Int64 = 0
    var title: String = ""
}

enum HomeVideoClickPolicy {
    static func resolveHomeCategoryVideoSourceRoute(categoryName: String) -> String {
        "home?category=\(categoryName)"
    }

    static func resolveIsVerticalForNavigation(cached: Bool?, fallback: Bool) -> Bool {
        cached ?? fallback
    }
}