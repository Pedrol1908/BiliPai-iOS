import Foundation

/// 上游 video/ui/overlay/PiliCollectionMenuSession.kt 的 Swift 对照：Pili 合集菜单会话（订阅状态可空、加载订阅、倒序切换、当前集 aid 解析、订阅 ID 与切换反馈）。
struct PiliCollectionMenuSessionSpec: Equatable {
    var isSubscribed: Bool?
    var isReversed: Bool
    var canToggleSubscription: Bool
    var canReverse: Bool
    var subscriptionId: Int64?
    var currentEpisodeAid: Int64?
}

func resolvePiliCollectionSubscriptionId(seasonId: Int64?, mid: Int64?) -> Int64? {
    guard let seasonId = seasonId, let mid = mid, seasonId > 0, mid > 0 else { return nil }
    return seasonId * 1_000_000 + mid % 1_000_000
}

func resolvePiliCollectionCurrentEpisodeAid(episodeAids: [(bvid: String, aid: Int64)], currentBvid: String) -> Int64? {
    episodeAids.first { $0.bvid == currentBvid }?.aid
}

func resolvePiliCollectionMenuSessionSpec(seasonId: Int64?, mid: Int64?, isSubscribed: Bool?, loadSubscription: Bool, isReversed: Bool, hasEpisodeList: Bool) -> PiliCollectionMenuSessionSpec {
    let subscription = loadSubscription ? isSubscribed : nil
    return PiliCollectionMenuSessionSpec(isSubscribed: subscription, isReversed: isReversed, canToggleSubscription: subscription != nil && mid != nil, canReverse: hasEpisodeList, subscriptionId: resolvePiliCollectionSubscriptionId(seasonId: seasonId, mid: mid), currentEpisodeAid: nil)
}

func resolveOptimisticSubscriptionState(current: Bool?, toggled: Bool) -> Bool { !(current ?? false) }