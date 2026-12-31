import Foundation

/// 上游 BangumiFollowStatusPolicy.kt 的 Swift 对照：追番状态选项/合并解析/分页预加载与目标集追番状态回查。
let FOLLOW_PRELOAD_PAGE_SIZE = 30
let FOLLOW_PRELOAD_MAX_PAGES = 30
let BANGUMI_FOLLOW_STATUS_UNFOLLOW = -1
let BANGUMI_FOLLOW_STATUS_WANT = 1
let BANGUMI_FOLLOW_STATUS_WATCHING = 2
let BANGUMI_FOLLOW_STATUS_WATCHED = 3

struct BangumiFollowSession: Equatable {
    let mid: Int64?
    let session: String?
}

struct FollowPreloadResult: Equatable {
    let total: Int
    let requestSucceeded: Bool
    var targetFollowStatus: Int? = nil
}

struct BangumiFollowStatusOption: Equatable {
    let status: Int
    let label: String
}

struct BangumiResolvedFollowStatus: Equatable {
    let isFollowing: Bool
    let followStatus: Int
}

struct BangumiUserStatus: Equatable {
    var follow: Int = 0
    var followStatus: Int = 0
}

struct BangumiFollowPageItem: Equatable {
    var seasonId: Int64 = 0
    var followStatus: Int = 0
}

struct BangumiFollowPageData: Equatable {
    var total: Int? = nil
    var ps: Int = 0
    var list: [BangumiFollowPageItem]? = nil
}

let BANGUMI_FOLLOW_STATUS_OPTIONS: [BangumiFollowStatusOption] = [
    BangumiFollowStatusOption(status: BANGUMI_FOLLOW_STATUS_WANT, label: "想看"),
    BangumiFollowStatusOption(status: BANGUMI_FOLLOW_STATUS_WATCHING, label: "在看"),
    BangumiFollowStatusOption(status: BANGUMI_FOLLOW_STATUS_WATCHED, label: "看过")
]

enum BangumiFollowStatusPolicy {
    static func isBangumiFollowed(_ userStatus: BangumiUserStatus?) -> Bool {
        guard let userStatus = userStatus else { return false }
        return userStatus.follow == 1 || userStatus.followStatus > 0
    }

    static func resolveBangumiFollowStatusLabel(_ userStatus: BangumiUserStatus?, defaultFollowLabel: String = "追番") -> String {
        if !isBangumiFollowed(userStatus) { return defaultFollowLabel }
        switch userStatus?.followStatus {
        case BANGUMI_FOLLOW_STATUS_WANT: return "想看"
        case BANGUMI_FOLLOW_STATUS_WATCHING: return "在看"
        case BANGUMI_FOLLOW_STATUS_WATCHED: return "看过"
        default: return "已追"
        }
    }

    static func resolveBangumiMergedFollowStatus(seasonId: Int64, apiUserStatus: BangumiUserStatus?, cachedFollow: [Int64: Bool], cachedStatus: [Int64: Int], followedSeasonIds: Set<Int64>) -> BangumiResolvedFollowStatus {
        if let status = cachedStatus[seasonId] { return BangumiResolvedFollowStatus(isFollowing: status > 0, followStatus: max(status, 0)) }
        if let isFollowing = cachedFollow[seasonId] {
            return BangumiResolvedFollowStatus(isFollowing: isFollowing, followStatus: isFollowing ? max(apiUserStatus?.followStatus ?? 0, BANGUMI_FOLLOW_STATUS_WANT) : 0)
        }
        if followedSeasonIds.contains(seasonId) { return BangumiResolvedFollowStatus(isFollowing: true, followStatus: max(apiUserStatus?.followStatus ?? 0, BANGUMI_FOLLOW_STATUS_WANT)) }
        let apiFollowing = isBangumiFollowed(apiUserStatus)
        return BangumiResolvedFollowStatus(isFollowing: apiFollowing, followStatus: apiFollowing ? max(apiUserStatus?.followStatus ?? 0, BANGUMI_FOLLOW_STATUS_WANT) : 0)
    }

    static func resolveFollowPreloadPageCount(total: Int, pageSize: Int, maxPages: Int) -> Int {
        if total <= 0 || pageSize <= 0 || maxPages <= 0 { return 0 }
        return min((total + pageSize - 1) / pageSize, maxPages)
    }

    static func preloadFollowedSeasonsForType(type: Int, followedSeasonIds: inout Set<Int64>, pageSize: Int = FOLLOW_PRELOAD_PAGE_SIZE, maxPages: Int = FOLLOW_PRELOAD_MAX_PAGES, targetSeasonId: Int64? = nil, sessionProvider: () -> BangumiFollowSession, fetchPage: (Int, Int, Int) async -> Result<BangumiFollowPageData, Error>) async -> FollowPreloadResult {
        if pageSize <= 0 || maxPages <= 0 { return FollowPreloadResult(total: 0, requestSucceeded: false) }
        var total = 0
        var requestSucceeded = false
        var effectivePageSize = pageSize
        var targetFollowStatus: Int? = nil
        let session = sessionProvider()
        var collectedIds = Set<Int64>()
        for page in 1...maxPages {
            if targetSeasonId != nil && page > 1 { try? await Task.sleep(nanoseconds: 120_000_000) }
            if session != sessionProvider() { return FollowPreloadResult(total: 0, requestSucceeded: false) }
            let pageResult = await fetchPage(type, page, pageSize)
            if session != sessionProvider() { return FollowPreloadResult(total: 0, requestSucceeded: false) }
            guard let data = try? pageResult.get() else { break }
            requestSucceeded = true
            if page == 1 {
                total = max(data.total ?? 0, 0)
                if data.ps > 0 { effectivePageSize = data.ps }
            }
            let list = data.list ?? []
            if !list.isEmpty { collectedIds.formUnion(list.map { $0.seasonId }) }
            if let target = list.first(where: { $0.seasonId == targetSeasonId }) {
                targetFollowStatus = max(target.followStatus, BANGUMI_FOLLOW_STATUS_WANT)
                break
            }
            let responsePageSize = data.ps > 0 ? data.ps : effectivePageSize
            let reachedEndByCount = total > 0 && page * responsePageSize >= total
            let reachedEndByPageSize = list.count < responsePageSize
            if list.isEmpty || reachedEndByCount || reachedEndByPageSize { break }
        }
        if session != sessionProvider() { return FollowPreloadResult(total: 0, requestSucceeded: false) }
        followedSeasonIds.formUnion(collectedIds)
        return FollowPreloadResult(total: total, requestSucceeded: requestSucceeded, targetFollowStatus: targetFollowStatus)
    }
}