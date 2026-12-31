import Foundation

/// 上游 home/HomeFollowFeedSource.kt 的 Swift 对照：关注视频流基线探测、增量/整页请求决策与探测到新内容后的整页替换。
struct HomeFollowFeedRequestDecision: Equatable {
    let refresh: Bool
    let incremental: Bool
    let probeWithBaseline: Bool
}

struct HomeFollowFeedResponse<Feed: Equatable>: Equatable {
    let feed: Feed
    let forceReplace: Bool
    let refreshUpdateNum: Int
}

func resolveHomeFollowFeedRequest(isLoadMore: Bool, isManualRefresh: Bool, incrementalRefreshEnabled: Bool, baseline: String) -> HomeFollowFeedRequestDecision {
    let hasBaseline = !baseline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    let probeWithBaseline = isManualRefresh && !isLoadMore && hasBaseline
    let refresh = !isLoadMore
    let incremental = probeWithBaseline || (!isLoadMore && incrementalRefreshEnabled)
    return HomeFollowFeedRequestDecision(refresh: refresh, incremental: incremental, probeWithBaseline: probeWithBaseline)
}

func shouldFullReplaceFollowFeedAfterBaselineProbe(incrementalRefreshEnabled: Bool, apiUpdateNum: Int) -> Bool {
    !incrementalRefreshEnabled && apiUpdateNum > 0
}

func resolveHomeFollowFeedResponse<Feed: Equatable>(feed: Feed, updateNum: Int, probeWithBaseline: Bool, incrementalRefreshEnabled: Bool, fullFeed: Feed?) -> HomeFollowFeedResponse<Feed> {
    let forceReplace = probeWithBaseline && shouldFullReplaceFollowFeedAfterBaselineProbe(incrementalRefreshEnabled: incrementalRefreshEnabled, apiUpdateNum: updateNum)
    if forceReplace, let fullFeed {
        return HomeFollowFeedResponse(feed: fullFeed, forceReplace: true, refreshUpdateNum: updateNum)
    }
    return HomeFollowFeedResponse(feed: feed, forceReplace: false, refreshUpdateNum: updateNum)
}