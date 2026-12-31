import Foundation

/// 上游 HomePagerSyncPolicy.kt 的 Swift 对照：首页 Pager 用户滚动/分类内嵌/同步切换/初始页与回退分类。
enum HomeCategory: String, CaseIterable, Equatable {
    case recommend, follow, popular, anime, live, game, knowledge, tech, other
}

enum HomePagerTabEntry: Equatable {
    case partition, subscriptions, category(HomeCategory)
}

enum HomePagerSettledAction: Equatable {
    case none, switchCategory
}

enum HomePagerSyncPolicy {
    static func shouldEnableHomeTopPagerUserScroll(isTopLevelActive: Bool, hideTopTabs: Bool = false) -> Bool {
        isTopLevelActive
    }

    static func shouldDisplayHomeTopCategoryInline(_ category: HomeCategory?) -> Bool {
        category != nil
    }

    static func shouldSwitchHomeCategoryFromPager(isTopLevelActive: Bool, hasSyncedPagerWithState: Bool, pagerCurrentPage: Int, pagerScrolling: Bool, currentCategoryIndex: Int, programmaticPageSwitchInProgress: Bool = false) -> Bool {
        if !isTopLevelActive || !hasSyncedPagerWithState || pagerScrolling || programmaticPageSwitchInProgress { return false }
        return pagerCurrentPage != currentCategoryIndex
    }

    static func resolveHomePagerSettledAction(isTopLevelActive: Bool, hasSyncedPagerWithState: Bool, pagerCurrentPage: Int, pagerScrolling: Bool, currentCategoryIndex: Int, settledCategory: HomeCategory?, programmaticPageSwitchInProgress: Bool = false) -> HomePagerSettledAction {
        if !shouldSwitchHomeCategoryFromPager(isTopLevelActive: isTopLevelActive, hasSyncedPagerWithState: hasSyncedPagerWithState, pagerCurrentPage: pagerCurrentPage, pagerScrolling: pagerScrolling, currentCategoryIndex: currentCategoryIndex, programmaticPageSwitchInProgress: programmaticPageSwitchInProgress) { return .none }
        guard let settledCategory = settledCategory else { return .none }
        return shouldDisplayHomeTopCategoryInline(settledCategory) ? .switchCategory : .none
    }

    static func shouldUseInitialHomePagerSnap(hasSyncedPagerWithState: Bool, targetPage: Int) -> Bool {
        !hasSyncedPagerWithState && targetPage >= 0
    }

    static func shouldSkipHomePagerStateDrive(hasSyncedPagerWithState: Bool, lastDrivenCategory: HomeCategory?, currentCategory: HomeCategory, lastDrivenEntry: HomePagerTabEntry? = nil, targetEntry: HomePagerTabEntry? = nil) -> Bool {
        if !hasSyncedPagerWithState { return false }
        if let targetEntry = targetEntry, lastDrivenEntry != targetEntry { return false }
        return lastDrivenCategory == currentCategory
    }

    static func shouldAnimateHomePagerToCategory(hasSyncedPagerWithState: Bool, targetPage: Int, pagerCurrentPage: Int, pagerScrolling: Bool, programmaticPageSwitchInProgress: Bool) -> Bool {
        if !hasSyncedPagerWithState || targetPage < 0 || targetPage == pagerCurrentPage || pagerScrolling || programmaticPageSwitchInProgress { return false }
        return true
    }

    static func resolveHomeInitialTopTabPage(topTabEntries: [HomePagerTabEntry], currentCategory: HomeCategory, displayedTabIndex: Int, displayedTabEntry: HomePagerTabEntry? = nil) -> Int {
        if topTabEntries.isEmpty { return 0 }
        if let displayedTabEntry = displayedTabEntry {
            if let explicitIndex = topTabEntries.firstIndex(of: displayedTabEntry) { return explicitIndex }
            if let categoryIndex = topTabEntries.firstIndex(of: .category(currentCategory)) { return categoryIndex }
            if let firstCategoryIndex = topTabEntries.firstIndex(where: { if case .category = $0 { return true }; return false }) { return firstCategoryIndex }
            return 0
        }
        let safeDisplayedIndex = min(max(displayedTabIndex, 0), topTabEntries.count - 1)
        let displayedEntry = topTabEntries[safeDisplayedIndex]
        if displayedEntry == .partition || displayedEntry == .subscriptions || displayedEntry == .category(currentCategory) { return safeDisplayedIndex }
        if let categoryIndex = topTabEntries.firstIndex(of: .category(currentCategory)) { return categoryIndex }
        if let firstCategoryIndex = topTabEntries.firstIndex(where: { if case .category = $0 { return true }; return false }) { return firstCategoryIndex }
        return 0
    }

    static func shouldTreatInitialHomePagerPageAsSyncedWithState(initialEntry: HomePagerTabEntry?, currentCategory: HomeCategory, displayedTabEntry: HomePagerTabEntry? = nil) -> Bool {
        if let displayedTabEntry = displayedTabEntry { return initialEntry == displayedTabEntry }
        return initialEntry == .partition || initialEntry == .subscriptions || initialEntry == .category(currentCategory)
    }

    static func resolveHomePagerTargetPage(topTabEntries: [HomePagerTabEntry], retainedEntry: HomePagerTabEntry?, currentCategory: HomeCategory, hasSyncedPagerWithState: Bool, displayedTabEntry: HomePagerTabEntry? = nil) -> Int {
        if topTabEntries.isEmpty { return -1 }
        let targetEntry: HomePagerTabEntry
        if let displayedTabEntry = displayedTabEntry { targetEntry = displayedTabEntry }
        else if retainedEntry == .partition { targetEntry = .partition }
        else if retainedEntry == .subscriptions { targetEntry = .subscriptions }
        else { targetEntry = .category(currentCategory) }
        if let targetIndex = topTabEntries.firstIndex(of: targetEntry) { return targetIndex }
        if let categoryIndex = topTabEntries.firstIndex(of: .category(currentCategory)) { return categoryIndex }
        return topTabEntries.firstIndex(where: { if case .category = $0 { return true }; return false }) ?? -1
    }

    static func resolveHomeFallbackVisibleCategoryTab(topTabEntries: [HomePagerTabEntry], currentCategory: HomeCategory) -> (Int, HomeCategory)? {
        let visibleCategories = topTabEntries.compactMap { entry -> HomeCategory? in
            if case .category(let category) = entry { return category }
            return nil
        }
        guard let firstVisible = visibleCategories.first else { return nil }
        if visibleCategories.contains(currentCategory) { return nil }
        guard let fallbackIndex = topTabEntries.firstIndex(of: .category(firstVisible)) else { return nil }
        return (fallbackIndex, firstVisible)
    }
}