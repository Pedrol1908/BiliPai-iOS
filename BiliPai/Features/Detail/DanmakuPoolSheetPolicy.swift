import Foundation

/// 上游 video/ui/components/DanmakuPoolSheet.kt 的 Swift 对照：弹幕池面板（行内边距 12/8dp、内高 24dp 与最小高 40dp、搜索框边框 0.5dp 与 时间/热度 两种排序）。
let DANMAKU_POOL_ROW_HORIZONTAL_PADDING_DP: Float = 12
let DANMAKU_POOL_ROW_VERTICAL_PADDING_DP: Float = 8
let DANMAKU_POOL_ROW_INNER_HEIGHT_DP: Float = 24
let DANMAKU_POOL_ROW_MIN_HEIGHT_DP: Float = 24 + 8 * 2
let DANMAKU_POOL_SEARCH_BORDER_WIDTH_DP: Float = 0.5

enum DanmakuPoolSortModeSpec: String, Equatable, CaseIterable {
    case time = "TIME", hot = "HOT"

    var label: String { self == .time ? "时间" : "热度" }
}

func filterDanmakuPoolItemsSpec(items: [(id: String, text: String, timeMs: Int64, hotScore: Int)], query: String, sortMode: DanmakuPoolSortModeSpec) -> [(id: String, text: String, timeMs: Int64, hotScore: Int)] {
    let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let filtered = keyword.isEmpty ? items : items.filter { $0.text.lowercased().contains(keyword) }
    switch sortMode {
    case .time: return filtered.sorted { $0.timeMs < $1.timeMs }
    case .hot: return filtered.sorted { $0.hotScore > $1.hotScore }
    }
}