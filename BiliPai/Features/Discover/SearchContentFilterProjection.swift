import Foundation

/// 上游 search/SearchContentFilterProjection.kt 的 Swift 对照：搜索分页过滤（视频/UP 及其嵌套视频/直播/直播用户）、可见与原始计数、标签补取与按 bvid 剔除。
struct SearchVideoItemInput: Equatable {
    let bvid: String
    var id: Int64 = 0
    var title: String = ""
    var mid: Int64 = 0
    var author: String = ""

    init(bvid: String, id: Int64 = 0, title: String = "", mid: Int64 = 0, author: String = "") {
        self.bvid = bvid
        self.id = id
        self.title = title
        self.mid = mid
        self.author = author
    }
}

struct SearchUpItemInput: Equatable {
    let mid: Int64
    var res: [SearchVideoItemInput] = []

    init(mid: Int64, res: [SearchVideoItemInput] = []) {
        self.mid = mid
        self.res = res
    }
}

struct SearchRoomItemInput: Equatable {
    let uid: Int64
    var roomId: Int64 = 0

    init(uid: Int64, roomId: Int64 = 0) {
        self.uid = uid
        self.roomId = roomId
    }
}

struct SearchResultPageInput: Equatable {
    var searchResults: [SearchVideoItemInput] = []
    var upResults: [SearchUpItemInput] = []
    var liveResults: [SearchRoomItemInput] = []
    var liveUserResults: [SearchRoomItemInput] = []
    var bangumiResults: [String] = []
    var matchResults: [String] = []
    var activityResults: [String] = []
    var articleResults: [String] = []
    var topicResults: [String] = []
    var photoResults: [String] = []
    var emptyStateReason: String? = nil
}

struct SearchContentFilterRules: Equatable {
    var blockedMids: Set<Int64> = []
    var blockedBvids: Set<String> = []
}

func projectSearchResultPage(_ page: SearchResultPageInput, rules: SearchContentFilterRules, keepVideo: (SearchVideoItemInput) -> Bool) -> SearchResultPageInput {
    let filtered = page.searchResults.filter { keepVideo($0) && !rules.blockedBvids.contains($0.bvid) }
    let users = page.upResults.compactMap { up -> SearchUpItemInput? in
        if rules.blockedMids.contains(up.mid) { return nil }
        let nested = up.res.filter { keepVideo($0) && !rules.blockedBvids.contains($0.bvid) }
        if nested == up.res { return up }
        return SearchUpItemInput(mid: up.mid, res: nested)
    }
    let rooms = page.liveResults.filter { !rules.blockedMids.contains($0.uid) }
    let liveUsers = page.liveUserResults.filter { !rules.blockedMids.contains($0.uid) }
    let raw = searchPageRawCount(page)
    let visible = filtered.count + users.count + page.bangumiResults.count + page.matchResults.count + page.activityResults.count + rooms.count + liveUsers.count + page.articleResults.count + page.topicResults.count + page.photoResults.count
    var result = page
    result.searchResults = filtered
    result.upResults = users
    result.liveResults = rooms
    result.liveUserResults = liveUsers
    if raw > 0 { result.emptyStateReason = resolveSearchEmptyStateReason(raw: raw, visible: visible) }
    return result
}

func searchPageRawCount(_ page: SearchResultPageInput) -> Int {
    page.searchResults.count + page.upResults.count + page.bangumiResults.count + page.matchResults.count + page.activityResults.count + page.liveResults.count + page.liveUserResults.count + page.articleResults.count + page.topicResults.count + page.photoResults.count
}

func searchPageVisibleCount(_ page: SearchResultPageInput) -> Int {
    page.searchResults.count + page.upResults.count + page.bangumiResults.count + page.matchResults.count + page.activityResults.count + page.liveResults.count + page.liveUserResults.count + page.articleResults.count + page.topicResults.count + page.photoResults.count
}

func resolveSearchEmptyStateReason(raw: Int, visible: Int) -> String {
    if raw <= 0 { return "empty" }
    return visible == 0 ? "filtered" : "visible"
}

func videoItemsForTagBackfill(pages: [SearchResultPageInput], currentPage: SearchResultPageInput) -> [SearchVideoItemInput] {
    var result: [SearchVideoItemInput] = []
    var seen = Set<String>()
    for page in pages + [currentPage] {
        var candidates = page.searchResults
        for up in page.upResults { candidates.append(contentsOf: up.res) }
        for item in candidates where !item.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && seen.insert(item.bvid).inserted {
            result.append(item)
        }
    }
    return result
}

func withoutBlockedVideoTags(_ page: SearchResultPageInput, blockedBvids: Set<String>) -> SearchResultPageInput {
    if blockedBvids.isEmpty { return page }
    var result = page
    result.searchResults = page.searchResults.filter { !blockedBvids.contains($0.bvid) }
    result.upResults = page.upResults.map { up in
        let nested = up.res.filter { !blockedBvids.contains($0.bvid) }
        return nested == up.res ? up : SearchUpItemInput(mid: up.mid, res: nested)
    }
    return result
}