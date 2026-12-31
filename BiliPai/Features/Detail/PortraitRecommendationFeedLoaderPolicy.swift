import Foundation

/// 上游 video/ui/pager/PortraitRecommendationFeedLoader.kt 的 Swift 对照：竖屏续播推荐管线（Story 优先、首页回退、相关推荐兜底与尝试上限）。
struct PortraitRecommendationBatchRequest: Equatable {
    let currentBvid: String
    let currentAid: Int64
    let startingStoryDisplayId: Int
    let startingHomeFeedCursor: Int
    let onlyVertical: Bool
    let minVerticalRatio: Float
    let recommendationShuffleSeed: Int
    let existingBvids: Set<String>
    let precedingOwnerMid: Int64
    let targetBatchSize: Int

    init(currentBvid: String, currentAid: Int64, startingStoryDisplayId: Int = 0, startingHomeFeedCursor: Int = 0, onlyVertical: Bool = false, minVerticalRatio: Float = 0, recommendationShuffleSeed: Int = 0, existingBvids: Set<String> = [], precedingOwnerMid: Int64 = 0, targetBatchSize: Int = 8) {
        self.currentBvid = currentBvid
        self.currentAid = currentAid
        self.startingStoryDisplayId = startingStoryDisplayId
        self.startingHomeFeedCursor = startingHomeFeedCursor
        self.onlyVertical = onlyVertical
        self.minVerticalRatio = minVerticalRatio
        self.recommendationShuffleSeed = recommendationShuffleSeed
        self.existingBvids = existingBvids
        self.precedingOwnerMid = precedingOwnerMid
        self.targetBatchSize = targetBatchSize
    }
}

struct PortraitRecommendationBatchResult<Item: Equatable>: Equatable {
    let appendItems: [Item]
    let nextStoryDisplayId: Int
    let nextHomeFeedCursor: Int
}

func fetchPortraitRecommendationAppendBatch<Item: Equatable>(request: PortraitRecommendationBatchRequest, fetchAttemptLimit: Int, fetchStoryPage: (Int64, String, Int) async -> [Item], fetchHomePage: (Int) async -> [Item], fetchRelated: (String) async -> [Item], filterVertical: ([Item], Bool, Float) async -> [Item], finalizeItems: ([Item]) async -> [Item]) async -> PortraitRecommendationBatchResult<Item> {
    var verifiedRecommendations: [Item] = []
    var nextStoryDisplayId = request.startingStoryDisplayId
    var nextHomeFeedCursor = request.startingHomeFeedCursor
    let limit = max(fetchAttemptLimit, 0)
    var storyAttempts = 0
    while storyAttempts < limit && verifiedRecommendations.count < request.targetBatchSize {
        let storyPage = await fetchStoryPage(request.currentAid, request.currentBvid, nextStoryDisplayId)
        nextStoryDisplayId += 1
        storyAttempts += 1
        if storyPage.isEmpty { break }
        let storyFiltered = await filterVertical(storyPage, request.onlyVertical, request.minVerticalRatio)
        verifiedRecommendations += storyFiltered
    }
    var homeAttempts = 0
    while homeAttempts < limit && verifiedRecommendations.count < request.targetBatchSize {
        let homePage = await fetchHomePage(nextHomeFeedCursor)
        nextHomeFeedCursor += 1
        homeAttempts += 1
        if homePage.isEmpty { break }
        let homeFiltered = await filterVertical(homePage, request.onlyVertical, request.minVerticalRatio)
        verifiedRecommendations += homeFiltered
    }
    var relatedFallback: [Item] = []
    if verifiedRecommendations.count < request.targetBatchSize {
        let related = await fetchRelated(request.currentBvid)
        relatedFallback = await filterVertical(related, request.onlyVertical, request.minVerticalRatio)
    }
    let candidates = verifiedRecommendations + relatedFallback
    let appendItems = await finalizeItems(candidates)
    return PortraitRecommendationBatchResult(appendItems: appendItems, nextStoryDisplayId: nextStoryDisplayId, nextHomeFeedCursor: nextHomeFeedCursor)
}