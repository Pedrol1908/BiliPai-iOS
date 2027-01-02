import Foundation

/// 上游 video/ui/components/CommentSearchSheet.kt 的 Swift 对照：评论搜索抽屉（最热/最新排序、全部评论/只看UP主/充电评论三范围与主评论/子评论条目结构）。
enum CommentSearchSortModeSpec: String, Equatable, CaseIterable {
    case hot = "HOT", time = "TIME"
    var label: String { self == .hot ? "最热" : "最新" }
}

enum CommentSearchScopeSpec: String, Equatable, CaseIterable {
    case all = "ALL", upOnly = "UP_ONLY", charged = "CHARGED"
    var label: String {
        switch self {
        case .all: return "全部评论"
        case .upOnly: return "只看UP主"
        case .charged: return "充电评论"
        }
    }
}

struct CommentSearchEntrySpec: Equatable {
    var replyId: Int64
    var text: String
    var authorMid: Int64
    var likeCount: Int
    var isSubReply: Bool
    var isUp: Bool
    var isCharged: Bool
}

func filterCommentSearchEntriesSpec(_ entries: [CommentSearchEntrySpec], query: String, scope: CommentSearchScopeSpec, sort: CommentSearchSortModeSpec) -> [CommentSearchEntrySpec] {
    let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let scoped = entries.filter { entry in
        let matchesQuery = keyword.isEmpty || entry.text.lowercased().contains(keyword)
        let matchesScope: Bool
        switch scope {
        case .all: matchesScope = true
        case .upOnly: matchesScope = entry.isUp
        case .charged: matchesScope = entry.isCharged
        }
        return matchesQuery && matchesScope
    }
    if sort == .hot { return scoped.sorted { $0.likeCount > $1.likeCount } }
    return scoped.sorted { $0.replyId > $1.replyId }
}