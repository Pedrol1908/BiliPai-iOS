import Foundation

/// 上游 video/viewmodel/CommentSearchLoader.kt 的 Swift 对照：评论搜索有界顺序加载的结果计数、请求上限与主/楼中楼游标校验。
enum CommentSearchError: Error, Equatable {
    case mainCursorMissing
    case mainCursorStuck
    case subCursorMissing
}

struct CommentSearchReplyItem: Equatable {
    let rpid: Int64
    let repliesCount: Int

    init(rpid: Int64, repliesCount: Int = 0) {
        self.rpid = rpid
        self.repliesCount = repliesCount
    }
}

struct CommentSearchLoadResult: Equatable {
    let replies: [CommentSearchReplyItem]
    let totalCount: Int
    let isComplete: Bool
    let error: String?

    var loadedCount: Int {
        replies.reduce(0) { $0 + 1 + max($1.repliesCount, 0) }
    }
}

func hasReachedCommentSearchRequestLimit(requests: Int, maxRequests: Int) -> Bool {
    requests >= max(maxRequests, 1)
}

func resolveCommentSearchNextMainContinuation(cursorIsEnd: Bool, currentContinuation: String?, nextContinuation: String?) throws -> String? {
    if cursorIsEnd { return nil }
    guard let next = nextContinuation, !next.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw CommentSearchError.mainCursorMissing }
    if next == currentContinuation { throw CommentSearchError.mainCursorStuck }
    return next
}

func resolveCommentSearchNextSubOffset(cursorIsEnd: Bool, currentOffset: String?, nextOffset: String?) throws -> String? {
    if cursorIsEnd { return nil }
    guard let next = nextOffset, !next.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw CommentSearchError.subCursorMissing }
    if next == currentOffset { throw CommentSearchError.subCursorMissing }
    return next
}

func resolveCommentSearchFailureMessage(_ message: String?) -> String {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "评论加载失败，请稍后重试" : trimmed
}