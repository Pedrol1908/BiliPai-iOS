import Foundation

/// 上游 matchinfo/MatchInfoViewModel.kt 的 Swift 对照：比赛详情加载/刷新状态机（同 cid 已有结果不重载、刷新不覆盖加载中、过期请求丢弃）。
struct MatchInfoUiState: Equatable {
    var loading: Bool = false
    var refreshing: Bool = false
    var error: String? = nil
    var contestId: String? = nil
    var cid: Int64 = 0
}

struct MatchInfoLoadPolicy {
    var state = MatchInfoUiState()
    private(set) var requestGeneration: Int = 0

    mutating func load(cid: Int64) -> Int? {
        if self.state.cid == cid && state.contestId != nil { return nil }
        self.state = MatchInfoUiState(loading: true, refreshing: false, error: nil, contestId: nil, cid: cid)
        requestGeneration += 1
        return requestGeneration
    }

    mutating func refresh() -> Int? {
        if state.cid <= 0 || state.loading { return nil }
        state.refreshing = true
        state.error = nil
        requestGeneration += 1
        return requestGeneration
    }

    mutating func applyFailure(generation: Int, message: String?) {
        if generation != requestGeneration { return }
        let resolved = (message?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false) ? message! : "比赛详情加载失败"
        state = MatchInfoUiState(loading: false, refreshing: false, error: resolved, contestId: nil, cid: state.cid)
    }

mutating func applySuccess(generation: Int, code: Int, message: String, contestId: String?) {
        if generation != requestGeneration { return }
        if code != 0 { let msg = message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "比赛详情加载失败" : message; state = MatchInfoUiState(loading: false, refreshing: false, error: msg, contestId: nil, cid: state.cid); return }
        if contestId == nil { state = MatchInfoUiState(loading: false, refreshing: false, error: "比赛详情加载失败", contestId: nil, cid: state.cid); return }
        state = MatchInfoUiState(loading: false, refreshing: false, error: nil, contestId: contestId, cid: state.cid)
    }
}