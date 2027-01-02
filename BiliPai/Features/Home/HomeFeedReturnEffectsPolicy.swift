import Foundation

/// 上游 home/HomeFeedReturnEffects.kt 的 Swift 对照：首页 feed 返回效果（离开顶层时冻结锚点且不覆盖已同步快照；返回后按业务状态重新对齐 Pager 与滚动锚点）。
struct HomeFeedReturnEffectsSpec: Equatable {
    var shouldFreezeAnchor: Bool
    var shouldReplaceExistingCleanAnchor: Bool
    var shouldRealignPager: Bool
    var anchorCategoryKey: String
    var isTopLevelActive: Bool
}

func resolveHomeFeedReturnEffectsSpec(isTopLevelActive: Bool, currentCategoryKey: String, popularSubCategoryKey: String?, hasGridState: Bool, hasExistingAnchor: Bool, useRegularHomeGrid: Bool) -> HomeFeedReturnEffectsSpec {
    let key = (currentCategoryKey == "POPULAR" ? (popularSubCategoryKey ?? currentCategoryKey) : currentCategoryKey)
    return HomeFeedReturnEffectsSpec(shouldFreezeAnchor: !isTopLevelActive && hasGridState && !hasExistingAnchor, shouldReplaceExistingCleanAnchor: false, shouldRealignPager: isTopLevelActive, anchorCategoryKey: key, isTopLevelActive: isTopLevelActive)
}

func shouldReplaceHomeFeedAnchorSnapshotAfterVideoClick() -> Bool { false }
func shouldRealignHomePagerAfterSecondaryPageReturns() -> Bool { true }