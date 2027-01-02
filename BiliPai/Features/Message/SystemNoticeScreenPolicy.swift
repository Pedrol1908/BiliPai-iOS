import Foundation

/// 上游 message/feed/SystemNoticeScreen.kt 的 Swift 对照：系统通知流（首条 cursor 回写已读、末条 cursor 续页、刷新与错误文案、移除单项）。
struct SystemNoticeStateSpec: Equatable {
    var isLoading: Bool
    var isRefreshing: Bool
    var itemCount: Int
    var cursor: Int?
    var hasMore: Bool
    var errorMessage: String?
}

func shouldUpdateSystemNoticeReadCursor(firstCursor: Int?) -> Bool {
    guard let cursor = firstCursor else { return false }
    return cursor > 0
}

func resolveSystemNoticeCursor(_ cursors: [Int]) -> Int? { cursors.last }

func resolveSystemNoticeStateAfterLoad(cursors: [Int], isRefreshing: Bool) -> SystemNoticeStateSpec {
    let hasMore = !cursors.isEmpty
    return SystemNoticeStateSpec(isLoading: false, isRefreshing: false, itemCount: cursors.count, cursor: resolveSystemNoticeCursor(cursors), hasMore: hasMore, errorMessage: nil)
}

func resolveSystemNoticeErrorText(message: String?, isRefresh: Bool) -> String {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if !trimmed.isEmpty { return trimmed }
    return isRefresh ? "刷新失败" : "加载失败"
}

func removeSystemNoticeItem(_ cursors: [Int], id: Int) -> [Int] {
    cursors.enumerated().filter { $0.offset != id }.map { $0.element }
}