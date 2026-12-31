import Foundation

/// 上游 video/ui/components/VideoCommentSkeletonSlots.kt 的 Swift 对照：评论骨架独立槽位常量、动画参数与最小槽位数。
let VIDEO_COMMENT_ITEM_CONTENT_TYPE = "video_comment_item"
let VIDEO_COMMENT_SKELETON_CONTENT_TYPE = "video_comment_skeleton"
let VIDEO_COMMENT_FADE_IN_MILLIS = 220
let VIDEO_COMMENT_FADE_OUT_MILLIS = 160
let VIDEO_COMMENT_PLACEMENT_DAMPING: Float = 0.9
let VIDEO_COMMENT_PLACEMENT_STIFFNESS: Float = 220

func resolveVideoCommentSkeletonSlotIndices(slotCount: Int) -> [Int] {
    let count = max(slotCount, 1)
    return Array(0..<count)
}

func videoCommentSkeletonSlotKey(prefix: String, slotIndex: Int) -> String {
    "\(prefix)\(slotIndex)"
}