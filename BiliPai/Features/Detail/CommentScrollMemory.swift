import Foundation

/// 上游 CommentScrollMemory.kt 的 Swift 对照：仅保留当前评论主体与排序的位置。
enum CommentSortMode: Equatable { case hot, latest }

final class CommentScrollMemory {
    final class Session {
        let aid: Int64
        let sortMode: CommentSortMode
        var index: Int = 0
        var offset: Int = 0
        init(aid: Int64, sortMode: CommentSortMode) { self.aid = aid; self.sortMode = sortMode }
    }

    private var current: Session?

    func open(aid: Int64, sortMode: CommentSortMode) -> Session {
        if let current, current.aid == aid && current.sortMode == sortMode { return current }
        let session = Session(aid: aid, sortMode: sortMode)
        current = session
        return session
    }

    func save(session: Session, index: Int, offset: Int) {
        guard current === session else { return }
        session.index = max(index, 0)
        session.offset = max(offset, 0)
    }

    func clear() { current = nil }
}