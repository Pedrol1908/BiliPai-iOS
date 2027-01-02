import Foundation

/// 上游 live/LiveMatchViewModel.kt 的 Swift 对照：直播赛事页状态（按日期/游戏筛选、赛季与赛程分页、加载更多与错误、从 URL 提取 BV 号）。
struct LiveMatchUiState: Equatable {
    var dateEpochDay: Int64
    var gameId: Int
    var games: [String] = []
    var gamesError: String? = nil
    var seasons: [String] = []
    var seasonsLoading: Bool = false
    var seasonsError: String? = nil
    var contests: [String] = []
    var loading: Bool = true
    var loadingMore: Bool = false
    var error: String? = nil
    var hasMore: Bool = false
}

func liveMatchPlaybackBvid(url: String) -> String? {
    let pattern = "(?:^|/)(BV[0-9A-Za-z]+)"
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let ns = url as NSString
    guard let match = regex.firstMatch(in: url, range: NSRange(location: 0, length: ns.length)), match.numberOfRanges > 1 else { return nil }
    return ns.substring(with: match.range(at: 1))
}

func resolveLiveMatchUiStateAfterLoad(_ state: inout LiveMatchUiState, contests: [String], hasMore: Bool, append: Bool, errorMessage: String?) -> LiveMatchUiState {
    state.contests = append ? state.contests + contests : contests
    state.hasMore = hasMore
    state.loading = false
    state.loadingMore = false
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    state.error = trimmed.isEmpty ? nil : trimmed
    return state
}

func shouldLoadMoreLiveMatchContests(_ state: LiveMatchUiState) -> Bool { state.hasMore && !state.loadingMore && !state.loading }