import Foundation

/// 上游 audio/screen/PlayHistorySheet.kt 的 Swift 对照：播放历史面板（列表项标题/封面/当前播放标记、清空历史、点击播放、空态与加载更多）。
struct PlayHistoryItemSpec: Equatable {
    var id: String
    var title: String
    var coverUrl: String?
    var isCurrent: Bool
}

struct PlayHistorySheetSpec: Equatable {
    var items: [PlayHistoryItemSpec]
    var currentId: String?
    var showsEmptyState: Bool
    var canClear: Bool
    var hasMore: Bool
}

func resolvePlayHistorySheetSpec(items: [String], currentId: String?, hasMore: Bool) -> PlayHistorySheetSpec {
    let specs = items.map { PlayHistoryItemSpec(id: $0, title: $0, coverUrl: nil, isCurrent: $0 == currentId) }
    return PlayHistorySheetSpec(items: specs, currentId: currentId, showsEmptyState: items.isEmpty, canClear: !items.isEmpty, hasMore: hasMore)
}

func shouldConfirmPlayHistoryClear() -> Bool { true }
func resolvePlayHistoryRemovedItems(items: [String], cleared: Bool) -> [String] { cleared ? [] : items }