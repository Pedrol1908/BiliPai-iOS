import Foundation

/// 上游 comment/SubReplyPagingSource.kt 的 Swift 对照：楼中楼游标分页键推进、缺失/卡死游标校验与历史偏移记录。
enum SubReplyPagingError: Error, Equatable {
    case cursorMissing
    case cursorStuck
}

struct SubReplyPagingState {
    private var offsets: Set<String> = []

    mutating func resolveNextRequest(request: SubReplyPageRequest, cursorIsEnd: Bool, nextOffset: String) throws -> SubReplyPageRequest? {
        if cursorIsEnd { return nil }
        let trimmed = nextOffset.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { throw SubReplyPagingError.cursorMissing }
        if nextOffset == request.offset || offsets.contains(nextOffset) { throw SubReplyPagingError.cursorStuck }
        if let previous = request.offset { offsets.insert(previous) }
        return SubReplyPageRequest(page: request.page + 1, offset: nextOffset)
    }
}