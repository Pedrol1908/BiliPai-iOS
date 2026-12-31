import Foundation

/// 上游 search/SearchPagingSession.kt 的 Swift 对照：搜索分页键（页码 + gRPC 游标）、下一页推进判定与加载结果构造。
struct SearchPageKey: Equatable {
    let page: Int
    let cursor: String?

    init(page: Int, cursor: String? = nil) {
        self.page = page
        self.cursor = cursor
    }
}

struct SearchPageInfo: Equatable {
    let hasMore: Bool
    let fromGrpc: Bool
    let nextCursor: String?

    init(hasMore: Bool = false, fromGrpc: Bool = false, nextCursor: String? = nil) {
        self.hasMore = hasMore
        self.fromGrpc = fromGrpc
        self.nextCursor = nextCursor
    }
}

struct SearchPageChunk<PageState: Equatable>: Equatable {
    let page: PageState
    let info: SearchPageInfo
}

enum SearchPageLoadOutcome<PageState: Equatable>: Equatable {
    case page(chunks: [SearchPageChunk<PageState>], nextKey: SearchPageKey?)
    case failure(message: String)
}

func resolveSearchLoadKey(_ requested: SearchPageKey?) -> SearchPageKey {
    requested ?? SearchPageKey(page: 1, cursor: nil)
}

func canAdvanceSearchPage(_ info: SearchPageInfo) -> Bool {
    guard info.hasMore else { return false }
    if !info.fromGrpc { return true }
    let cursor = info.nextCursor?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return !cursor.isEmpty
}

func nextSearchPageKey(after key: SearchPageKey, info: SearchPageInfo) -> SearchPageKey? {
    guard canAdvanceSearchPage(info) else { return nil }
    return SearchPageKey(page: key.page + 1, cursor: info.nextCursor)
}

func resolveSearchPageLoadOutcome<PageState: Equatable>(requestedKey: SearchPageKey?, chunk: SearchPageChunk<PageState>) -> SearchPageLoadOutcome<PageState> {
    let key = resolveSearchLoadKey(requestedKey)
    let nextKey = nextSearchPageKey(after: key, info: chunk.info)
    return .page(chunks: [chunk], nextKey: nextKey)
}