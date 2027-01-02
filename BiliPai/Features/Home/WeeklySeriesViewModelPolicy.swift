import Foundation

/// 上游 home/WeeklySeriesViewModel.kt 的 Swift 对照：每周必看（9 字段状态默认值、初始期号「请求>0 优先否则期间最大号」、SavedState 键 weeklyNumber、仅号>0 且不同才重载、加载重置/期号失败「期数加载失败」/无期「暂无每周必看」/视频过滤非空 bvid/本期失败「本期加载失败」）。
let WEEKLY_SERIES_SAVED_NUMBER_KEY = "weeklyNumber"

struct WeeklySeriesUiStateSpec: Equatable {
    var number: Int? = nil
    var periods: [String] = []
    var videos: [String] = []
    var label: String = ""
    var subject: String = ""
    var reminder: String = ""
    var loading: Bool = true
    var error: String? = nil
    var periodsError: String? = nil
}

func resolveWeeklyInitialNumberSpec(requested: Int?, periodNumbers: [Int]) -> Int? {
    if let requested = requested, requested > 0 { return requested }
    if let maximum = periodNumbers.max(), maximum > 0 { return maximum }
    return nil
}

func shouldSelectWeeklyNumberSpec(_ number: Int, currentNumber: Int?) -> Bool {
    number > 0 && number != currentNumber
}

func resolveWeeklyLoadStartSpec(_ state: WeeklySeriesUiStateSpec) -> WeeklySeriesUiStateSpec {
    var next = state
    next.loading = true
    next.error = nil
    next.videos = []
    next.label = ""
    next.subject = ""
    next.reminder = ""
    return next
}

func resolveWeeklyNoNumberErrorSpec(periodsError: String?) -> String {
    periodsError ?? "暂无每周必看"
}

func resolveWeeklyPeriodErrorFallbackSpec(_ message: String?) -> String {
    let trimmed = (message ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "期数加载失败" : message!
}

func resolveWeeklyIssueErrorFallbackSpec(_ message: String?) -> String {
    let trimmed = (message ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "本期加载失败" : message!
}

func resolveWeeklyFilteredVideosSpec(_ bvids: [String]) -> [String] {
    bvids.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}