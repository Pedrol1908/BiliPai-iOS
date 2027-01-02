import Foundation

/// 上游 settings/FullscreenActionCountPreference.kt 的 Swift 对照：全屏互动计数显示开关摘要（全部关闭/顿号拼接）与默认副标题。
let FULLSCREEN_ACTION_COUNT_DEFAULT_SUBTITLE = "分别设置点赞数、评论数和收藏数"
let FULLSCREEN_ACTION_COUNT_ALL_OFF_TEXT = "全部关闭"

struct FullscreenActionCountOption: Equatable {
    var id: String
    var title: String
}

func resolveFullscreenActionCountSummary(visibleCounts: [FullscreenActionCountOption]?) -> String {
    guard let counts = visibleCounts else { return FULLSCREEN_ACTION_COUNT_DEFAULT_SUBTITLE }
    if counts.isEmpty { return FULLSCREEN_ACTION_COUNT_ALL_OFF_TEXT }
    return counts.map { $0.title }.joined(separator: "、")
}

func isFullscreenActionCountVisible(_ count: FullscreenActionCountOption, visibleCounts: [FullscreenActionCountOption]?) -> Bool {
    guard let counts = visibleCounts else { return false }
    return counts.contains(count)
}

func toggledFullscreenActionCountVisible(_ count: FullscreenActionCountOption, visibleCounts: [FullscreenActionCountOption]?, checked: Bool) -> [FullscreenActionCountOption]? {
    guard var counts = visibleCounts else { return nil }
    if checked { if !counts.contains(count) { counts.append(count) } }
    else { counts.removeAll { $0 == count } }
    return counts
}