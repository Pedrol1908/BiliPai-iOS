import Foundation

/// 上游 video/viewmodel/VideoCommentPagePreparation.kt 的 Swift 对照：评论首页置顶/热门/普通合并去重、置顶集合与已加载反应集合解析。
struct VideoCommentReplyItem: Equatable {
    let rpid: Int64
    let action: Int?
    let replies: [VideoCommentReplyItem]

    init(rpid: Int64, action: Int? = nil, replies: [VideoCommentReplyItem] = []) {
        self.rpid = rpid
        self.action = action
        self.replies = replies
    }
}

struct VideoCommentReplyData: Equatable {
    let topReplies: [VideoCommentReplyItem]
    let hots: [VideoCommentReplyItem]
    let replies: [VideoCommentReplyItem]

    init(topReplies: [VideoCommentReplyItem] = [], hots: [VideoCommentReplyItem] = [], replies: [VideoCommentReplyItem] = []) {
        self.topReplies = topReplies
        self.hots = hots
        self.replies = replies
    }
}

struct VideoCommentReactions: Equatable {
    private var loaded: Set<Int64> = []
    private var likes: Set<Int64> = []
    private var dislikes: Set<Int64> = []

    init(roots: [VideoCommentReplyItem]) {
        for root in roots {
            add(root)
            for child in root.replies { add(child) }
        }
    }

    private mutating func add(_ item: VideoCommentReplyItem) {
        loaded.insert(item.rpid)
        if item.action == 1 { likes.insert(item.rpid) }
        else if item.action == 2 { dislikes.insert(item.rpid) }
    }

    func resolve(existing: Set<Int64>, overrides: [Int64: Int], action: Int) -> Set<Int64> {
        var result = Set(existing.filter { loaded.contains($0) })
        result.formUnion(action == 1 ? likes : dislikes)
        for (id, value) in overrides {
            if value == action { result.insert(id) } else { result.remove(id) }
        }
        return result
    }
}

struct VideoCommentPage: Equatable {
    let data: VideoCommentReplyData
    let previous: [VideoCommentReplyItem]
    let replies: [VideoCommentReplyItem]
    let pinned: Set<Int64>?
    let reactions: VideoCommentReactions
}

func prepareVideoCommentPage(data: VideoCommentReplyData, page: Int, previous: [VideoCommentReplyItem]) -> VideoCommentPage {
    let top = page == 1 ? data.topReplies : []
    let roots = page == 1 ? top + data.hots : previous
    var seen: Set<Int64> = []
    var merged: [VideoCommentReplyItem] = []
    for item in roots + data.replies {
        if seen.insert(item.rpid).inserted { merged.append(item) }
    }
    let limited = merged.count > VIDEO_COMMENT_MAX_ITEMS ? Array(merged.prefix(VIDEO_COMMENT_MAX_ITEMS)) : merged
    return VideoCommentPage(
        data: data,
        previous: previous,
        replies: merged,
        pinned: page == 1 ? Set(top.map { $0.rpid }) : nil,
        reactions: VideoCommentReactions(roots: limited)
    )
}