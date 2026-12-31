import Foundation

/// 上游 video/ui/section/PartResumeNoticeChip.kt 的 Swift 对照：分 P 续播提示左滑阈值、5 秒自动隐藏与仅允许向左拖出。
let PART_RESUME_DISMISS_THRESHOLD_PX: Float = 96
let PART_RESUME_NOTICE_DURATION_MS: Int64 = 5_000

func resolvePartResumeNoticeTimeoutMs(recommendedTimeoutMs: Int64?) -> Int64 {
    recommendedTimeoutMs ?? PART_RESUME_NOTICE_DURATION_MS
}

func resolvePartResumeNoticeDragOffset(currentOffsetX: Float, dragAmount: Float) -> Float {
    min(currentOffsetX + dragAmount, 0)
}

func shouldDismissPartResumeNotice(offsetX: Float) -> Bool {
    offsetX <= -PART_RESUME_DISMISS_THRESHOLD_PX
}

func resolvePartResumeNoticeDragEndOffset() -> Float { 0 }