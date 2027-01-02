import Foundation

/// 上游 search/SearchScreenState.kt 的 Swift 对照：搜索页壳状态（23 字段的页面壳投影但只观察导航/筛选/输入非空、hasQuery=query.isNotBlank()、落地页 10 字段状态模型）。
struct SearchScreenStateSpec: Equatable {
    var hasQuery: Bool
    var articleCategory: String
    var articleOrder: String
    var defaultSearchHint: String
    var defaultSearchKeyword: String
    var easterEggMessage: String?
    var isSearching: Bool
    var liveOrder: String
    var photoCategory: String
    var photoOrder: String
    var pubBegin: Int64?
    var pubEnd: Int64?
    var pubTimeType: String
    var searchDurations: Set<String>
    var searchOrder: String
    var searchSessionId: Int64
    var searchType: String
    var searchTypeCounts: [String: Int]
    var showResults: Bool
    var upOrder: String
    var upOrderSort: String
    var upUserType: String
    var videoTid: Int
}

struct SearchLandingStateSpec: Equatable {
    var hotList: [String]
    var hotListError: String?
    var isRefreshingHotList: Bool
    var discoverTitle: String
    var discoverList: [String]
    var discoverListError: String?
    var isRefreshingDiscoverList: Bool
    var historyList: [String]
    var recordSearchHistory: Bool
    var globalPrivacyMode: Bool
}

func resolveSearchHasQuerySpec(query: String) -> Bool {
    !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func searchScreenStateProjectionFieldCountSpec() -> Int { 23 }

func searchLandingStateProjectionFieldCountSpec() -> Int { 10 }