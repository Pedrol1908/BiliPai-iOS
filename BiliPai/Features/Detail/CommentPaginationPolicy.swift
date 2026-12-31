import Foundation

/// 上游 video/viewmodel/CommentPaginationPolicy.kt 与 core-data CommentPaginationPolicy.kt 的 Swift 对照：
/// 评论分页、楼中楼计数与排序模式纯判定规则（feature 原入口委托共享实现）。
enum SubReplySortMode: Int, Equatable {
    case time = 2
    case hot = 3

    var apiMode: Int { rawValue }
    var label: String { self == .time ? "按时间" : "按热度" }
    func toggled() -> SubReplySortMode { self == .time ? .hot : .time }
}

struct CommentPageResolution: Equatable {
    let totalCount: Int
    let isEnd: Bool
}

struct CommentCursorInfo: Equatable {
    var allCount: Int = 0
    var next: Int = 0
    var isEnd: Bool = false
}

func resolveCommentPageResolution(allCount: Int, cursor: CommentCursorInfo, pageIsEnd: Bool, pageToLoad: Int, previousRepliesSize: Int, combinedRepliesSize: Int, newRepliesSize: Int, fallbackCount: Int) -> CommentPageResolution {
    let totalCount = max(max(allCount, fallbackCount), max(combinedRepliesSize, 0))
    let uniqueGrowth = max(combinedRepliesSize - previousRepliesSize, 0)
    let hasCursorPaginationSignal = cursor.allCount > 0 || cursor.next > 0 || cursor.isEnd
    let isEnd: Bool
    if hasCursorPaginationSignal {
        isEnd = cursor.isEnd || (pageToLoad > 1 && uniqueGrowth == 0)
    } else {
        isEnd = pageIsEnd || (newRepliesSize == 0 && combinedRepliesSize == 0) || (pageToLoad > 1 && uniqueGrowth == 0)
    }
    return CommentPageResolution(totalCount: totalCount, isEnd: isEnd)
}

func resolveSubReplyRemoteTotalCount(pageCount: Int, rootRcount: Int = 0, rootCount: Int = 0, cursorAllCount: Int = 0, rootReplyRcount: Int = 0, rootReplyCount: Int = 0, pageAcount: Int = 0) -> Int {
    let candidates = [pageCount, rootRcount, rootCount, cursorAllCount, rootReplyRcount, rootReplyCount, pageAcount]
    return candidates.filter { $0 > 0 }.max() ?? 0
}

func resolveSubReplyLoadedTotalCount(rootReplyCount: Int = 0, rootReplyRcount: Int = 0, rootRepliesCount: Int = 0, loadedReplyCount: Int, remoteReplyCount: Int, previousTotalCount: Int = 0) -> Int {
    let rootDeclaredCount = max(max(rootReplyCount, rootReplyRcount), rootRepliesCount)
    return max(max(max(previousTotalCount, rootDeclaredCount), remoteReplyCount), max(loadedReplyCount, 0))
}

func resolveSubReplyPageEnd(cursorIsEnd: Bool, fetchedReplyCount: Int, loadedReplyCount: Int, remoteReplyCount: Int, requestedPage: Int = 1, pageSize: Int = 20, restPageCount: Int = 0, restPageNum: Int = 0, restPageSize: Int = 0) -> Bool {
    let safeLoadedCount = max(loadedReplyCount, 0)
    let declaredTotal = max(max(restPageCount, remoteReplyCount), 0)
    if declaredTotal > 0 && safeLoadedCount >= declaredTotal { return true }
    if restPageCount > 0 && restPageNum > 0 && restPageSize > 0 {
        if restPageNum * restPageSize < declaredTotal { return false }
        return fetchedReplyCount <= 0 || safeLoadedCount >= declaredTotal
    }
    if declaredTotal > safeLoadedCount {
        let safePageSize = max(pageSize, 1)
        let expectedLastPage = (declaredTotal + safePageSize - 1) / safePageSize
        return max(requestedPage, 1) >= expectedLastPage
    }
    return cursorIsEnd || fetchedReplyCount <= 0
}

func isSortedSubReplyPageEnd(cursorIsEnd: Bool, nextOffset: String?) -> Bool {
    if cursorIsEnd { return true }
    guard let next = nextOffset else { return true }
    return next.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}