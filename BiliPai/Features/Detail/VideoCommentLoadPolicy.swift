import Foundation

/// 上游 video/viewmodel/VideoCommentLoadPolicy.kt 的 Swift 对照：评论分页常量、骨架槽位估算、缓存键与进程级 LRU 首屏缓存。
let VIDEO_COMMENT_PAGE_SIZE = 30
let VIDEO_COMMENT_SKELETON_SLOT_HEIGHT_DP: Float = 130
let VIDEO_COMMENT_SKELETON_MIN_SLOTS = 3
let VIDEO_COMMENT_SKELETON_MAX_SLOTS = 8
let VIDEO_COMMENT_MAX_ITEMS = 600
let VIDEO_SUB_REPLY_MAX_ITEMS = 400
let VIDEO_COMMENT_CACHE_MAX_REPLIES = 80

func resolveVideoCommentSkeletonSlotCount(viewportHeightDp: Int) -> Int {
    if viewportHeightDp <= 0 { return VIDEO_COMMENT_SKELETON_MIN_SLOTS }
    let estimated = Int(ceil(Double(viewportHeightDp) / Double(VIDEO_COMMENT_SKELETON_SLOT_HEIGHT_DP)))
    return min(max(estimated, VIDEO_COMMENT_SKELETON_MIN_SLOTS), VIDEO_COMMENT_SKELETON_MAX_SLOTS)
}

func videoCommentCacheKey(oid: Int64, type: Int, sortModeApiMode: Int, viewerMid: Int64) -> String {
    "\(oid)#\(type)#\(sortModeApiMode)#\(viewerMid)"
}

struct VideoCommentCacheSnapshot: Equatable {
    let repliesCount: Int
    let replyCount: Int
    let nextPage: Int
    let isEnd: Bool
    let grpcNextOffset: String?
    let upMid: Int64
    let pinnedReplyIds: Set<Int64>
    let subjectKey: String
    let cachedAtMs: Int64
}

final class VideoCommentCache {
    private let maxEntries: Int
    private let lock = NSLock()
    private var entries: [String: VideoCommentCacheSnapshot] = [:]
    private var order: [String] = []
    private var generationValue: Int64 = 0

    init(maxEntries: Int = 12) {
        self.maxEntries = max(maxEntries, 1)
    }

    var generation: Int64 {
        lock.lock(); defer { lock.unlock() }
        return generationValue
    }

    func get(key: String) -> VideoCommentCacheSnapshot? {
        lock.lock(); defer { lock.unlock() }
        guard let snapshot = entries[key] else { return nil }
        entries.removeValue(forKey: key)
        order.removeAll { $0 == key }
        entries[key] = snapshot
        order.append(key)
        return snapshot
    }

    func put(key: String, snapshot: VideoCommentCacheSnapshot, expectedGeneration: Int64? = nil) {
        lock.lock(); defer { lock.unlock() }
        let expected = expectedGeneration ?? generationValue
        if expected != generationValue || key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || snapshot.repliesCount <= 0 { return }
        entries.removeValue(forKey: key)
        order.removeAll { $0 == key }
        if snapshot.repliesCount > VIDEO_COMMENT_CACHE_MAX_REPLIES { return }
        entries[key] = snapshot
        order.append(key)
        while entries.count > maxEntries, let oldest = order.first {
            order.removeFirst()
            entries.removeValue(forKey: oldest)
        }
    }

    func size() -> Int {
        lock.lock(); defer { lock.unlock() }
        return entries.count
    }

    func clear() {
        lock.lock(); defer { lock.unlock() }
        generationValue += 1
        entries.removeAll()
        order.removeAll()
    }
}

let sharedVideoCommentCache = VideoCommentCache()