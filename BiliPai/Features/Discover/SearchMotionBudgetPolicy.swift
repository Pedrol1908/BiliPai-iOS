import Foundation

/// 上游 SearchMotionBudgetPolicy.kt 的 Swift 对照：搜索动效预算、Haze 源/卡片过渡、返回动作与落地页点击保护。
enum SearchMotionBudget: Equatable {
    case full, reduced
}

enum SearchBackAction: Equatable {
    case returnToLanding, leaveSearch
}

struct SearchUiState: Equatable {
    var query: String = ""
    var suggestions: [String] = []
}

let SEARCH_LANDING_KEYWORD_CLICK_GUARD_MS: Int64 = 300

enum SearchMotionBudgetPolicy {
    static func resolveSearchMotionBudget(hasQuery: Bool, isSearching: Bool, isScrolling: Bool) -> SearchMotionBudget {
        (isSearching || (hasQuery && isScrolling)) ? .reduced : .full
    }

    static func shouldEnableSearchHazeSource(isSearching: Bool, startupSettled: Bool = true) -> Bool {
        startupSettled && !isSearching
    }

    static func shouldKeepSearchChromeBackdropSource(progressiveTopBlurEnabled: Bool, liquidGlassEnabled: Bool) -> Bool {
        progressiveTopBlurEnabled || liquidGlassEnabled
    }

    static func resolveEffectiveSearchMotionBudget(startupSettled: Bool, baseBudget: SearchMotionBudget) -> SearchMotionBudget {
        startupSettled ? baseBudget : .reduced
    }

    static func resolveEffectiveSearchCardTransitionEnabled(cardTransitionEnabled: Bool, motionBudget: SearchMotionBudget, isReturningFromVideoDetail: Bool) -> Bool {
        cardTransitionEnabled
    }

    static func shouldBootstrapSearchLandingData(showResults: Bool, query: String) -> Bool {
        !showResults && query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func shouldAutoFocusSearchField(startupSettled: Bool, query: String, showResults: Bool = false, autoFocusConsumed: Bool = false) -> Bool {
        startupSettled && query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !showResults && !autoFocusConsumed
    }

    static func resolveSearchBackAction(showResults: Bool, suggestionsVisible: Bool, searchFieldFocused: Bool, openedWithKeyword: Bool) -> SearchBackAction {
        (showResults && !openedWithKeyword) ? .returnToLanding : .leaveSearch
    }

    static func withEditedSearchQuery(_ state: SearchUiState, newQuery: String) -> SearchUiState {
        var updated = state
        if newQuery.trimmingCharacters(in: .whitespacesAndNewlines) != state.query.trimmingCharacters(in: .whitespacesAndNewlines) { updated.suggestions = [] }
        updated.query = newQuery
        return updated
    }

    static func shouldAcceptSearchLandingKeywordClick(clearedAtElapsedMs: Int64, nowElapsedMs: Int64) -> Bool {
        if clearedAtElapsedMs < 0 { return true }
        return nowElapsedMs - clearedAtElapsedMs >= SEARCH_LANDING_KEYWORD_CLICK_GUARD_MS
    }

    static func shouldForceLowBudgetSearchHeaderBlur(isSearching: Bool, isScrollingResults: Bool) -> Bool {
        isSearching && !isScrollingResults
    }
}