import Foundation

/// 上游 home/HomePagerSyncEffects.kt 的 Swift 对照：首页 Pager 同步（分类切换标记 300ms 后清除、仅顶层活跃且已完成首次对齐才反向同步、当前分类索引缺失回退 0、静止且非切换才回写显示页并保留条目、SWITCH_CATEGORY 才切分类、当前分类隐藏回退首个可见分类）。
let HOME_PAGER_SYNC_SWITCH_CLEAR_DELAY_MS: Int64 = 300

struct HomePagerSettledUpdateSpec: Equatable {
    let updatesDisplayedTab: Bool
    let updatesRetainedEntry: Bool
    let switchesCategory: Bool
}

func shouldRunHomePagerReverseSyncSpec(isTopLevelActive: Bool, hasSynced: Bool) -> Bool {
    isTopLevelActive && hasSynced
}

func resolveHomePagerCurrentCategoryIndexSpec(foundIndex: Int) -> Int {
    foundIndex >= 0 ? foundIndex : 0
}

func resolveHomePagerSettledUpdateSpec(settledPage: Int, settledEntryExists: Bool, isScrollInProgress: Bool, isSwitching: Bool, currentDisplayedIndex: Int, currentEntryMatches: Bool, settledAction: String) -> HomePagerSettledUpdateSpec {
    let canUpdate = !isScrollInProgress && !isSwitching && settledEntryExists
    let updatesDisplayed = canUpdate && (currentDisplayedIndex != settledPage || !currentEntryMatches)
    let switchesCategory = settledAction == "SWITCH_CATEGORY"
    return HomePagerSettledUpdateSpec(updatesDisplayedTab: updatesDisplayed, updatesRetainedEntry: canUpdate, switchesCategory: switchesCategory)
}

func shouldClearHomePagerSwitchingFlagSpec(wasSwitchingCategory: Bool) -> Bool {
    wasSwitchingCategory
}

func shouldFallbackToFirstVisibleHomeCategorySpec(hasFallback: Bool) -> Bool {
    hasFallback
}