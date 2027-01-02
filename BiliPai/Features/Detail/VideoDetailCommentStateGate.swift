import Foundation

/// 上游 video/screen/VideoDetailCommentStateScope.kt 的 Swift 对照：仅当评论区 surface 已挂载时才读取完整评论/楼中楼载荷。
struct VideoDetailCommentStateGate {
    static func shouldReadPayloads(isCommentSurfaceMounted: Bool) -> Bool { isCommentSurfaceMounted }

    static func readIfMounted<Comments, Thread>(isCommentSurfaceMounted: Bool, comments: () -> Comments, thread: () -> Thread) -> (comments: Comments, thread: Thread)? {
        guard isCommentSurfaceMounted else { return nil }
        return (comments(), thread())
    }
}