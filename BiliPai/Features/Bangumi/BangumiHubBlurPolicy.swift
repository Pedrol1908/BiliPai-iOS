import Foundation

/// 上游 BangumiHubBlurPolicy.kt 的 Swift 对照：追番 Hub 顶栏/底栏磨砂捕获时机（骨架屏分支不捕获）。
struct BangumiHubSectionState: Equatable {
    var isLoading: Bool = false
    var items: [String] = []
}

struct BangumiHubTimelineState: Equatable {
    var isLoading: Bool = false
    var days: [String] = []
}

struct BangumiHubHomeState: Equatable {
    var recommendations: BangumiHubSectionState = BangumiHubSectionState()
    var follows: BangumiHubSectionState = BangumiHubSectionState()
    var timeline: BangumiHubTimelineState = BangumiHubTimelineState()
}

struct BangumiHubIndexState: Equatable {
    var isConditionLoading: Bool = false
    var results: BangumiHubSectionState = BangumiHubSectionState()
}

struct BangumiHubFollowState: Equatable {
    var content: BangumiHubSectionState? = nil
}

struct BangumiHubFollowKey: Hashable {
    let channel: String
    let followStatus: Int
}

struct BangumiHubSearchState: Equatable {
    var results: BangumiHubSectionState = BangumiHubSectionState()
}

enum BangumiHubBlurPage: Equatable {
    case home, index, follow, search
}

struct BangumiHubUiState: Equatable {
    var page: BangumiHubBlurPage = .home
    var channel: String = ""
    var homeStates: [String: BangumiHubHomeState] = [:]
    var isLoggedIn: Bool = false
    var showPgcTimeline: Bool = false
    var indexCategory: String = ""
    var indexStates: [String: BangumiHubIndexState] = [:]
    var followStatus: Int = 0
    var followStates: [BangumiHubFollowKey: BangumiHubFollowState] = [:]
    var search: BangumiHubSearchState = BangumiHubSearchState()
}

enum BangumiHubBlurPolicy {
    static func shouldCaptureBangumiHubChrome(_ state: BangumiHubUiState) -> Bool {
        switch state.page {
        case .home:
            let home = state.homeStates[state.channel] ?? BangumiHubHomeState()
            if home.recommendations.isLoading && home.recommendations.items.isEmpty { return false }
            if state.isLoggedIn && home.follows.isLoading && home.follows.items.isEmpty { return false }
            if state.showPgcTimeline && home.timeline.isLoading && home.timeline.days.isEmpty { return false }
            return true
        case .index:
            let index = state.indexStates[state.indexCategory] ?? BangumiHubIndexState()
            if index.isConditionLoading { return false }
            if index.results.isLoading && index.results.items.isEmpty { return false }
            return true
        case .follow:
            let follow = state.followStates[BangumiHubFollowKey(channel: state.channel, followStatus: state.followStatus)]?.content
            if let follow = follow, follow.isLoading && follow.items.isEmpty { return false }
            return true
        case .search:
            let results = state.search.results
            return !((results.isLoading) && results.items.isEmpty)
        }
    }
}