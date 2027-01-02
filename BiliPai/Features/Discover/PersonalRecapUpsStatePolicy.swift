import Foundation

/// 上游 list/PersonalRecapUpsViewModel.kt 的 Swift 对照：年度回顾 UP 统计按时间窗缓存，重复选择同窗不重载，失败只记录错误信息。
struct PersonalRecapUpsUiState: Equatable {
    var window: String
    var stats: String? = nil
    var error: String? = nil
    var sortOrder: String = "VIDEO_COUNT"
}

struct PersonalRecapUpsSelection: Equatable {
    var shouldCancelLoad: Bool
    var shouldStartLoad: Bool
    var state: PersonalRecapUpsUiState
}

func selectPersonalRecapUpsWindow(current: PersonalRecapUpsUiState, target: String, cachedStats: [String: String], isLoadActive: Bool) -> PersonalRecapUpsSelection {
    if target == current.window && (current.stats != nil || isLoadActive) {
        return PersonalRecapUpsSelection(shouldCancelLoad: false, shouldStartLoad: false, state: current)
    }
    let cached = cachedStats[target]
    let next = PersonalRecapUpsUiState(window: target, stats: cached, error: nil, sortOrder: current.sortOrder)
    return PersonalRecapUpsSelection(shouldCancelLoad: true, shouldStartLoad: cached == nil, state: next)
}

func applyPersonalRecapUpsLoadSuccess(_ state: PersonalRecapUpsUiState, targetWindow: String, stats: String) -> (state: PersonalRecapUpsUiState, cacheEntry: (String, String)) {
    (PersonalRecapUpsUiState(window: targetWindow, stats: stats, error: nil, sortOrder: state.sortOrder), (targetWindow, stats))
}

func applyPersonalRecapUpsLoadFailure(_ state: PersonalRecapUpsUiState, targetWindow: String, message: String) -> PersonalRecapUpsUiState {
    if state.window != targetWindow { return state }
    var next = state
    next.error = message
    return next
}