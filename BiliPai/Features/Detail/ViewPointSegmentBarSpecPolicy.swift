import Foundation

/// 上游 video/ui/overlay/ViewPointSegmentBar.kt 的 Swift 对照：章节分段条（空段或 duration<=0 不渲染；15dp 条高、10sp 单行居中标题超宽等比缩放；灰底 0xFF757575 alpha 0.45、当前段 tint 0.22、已播 0.48、当前填充 0.74、播放头 1.5dp 白 0.92、分隔线 1dp 白 0.60 间隔 2dp、未到标签白 0.80；点击位置换算毫秒命中章节，章节变化才触发轻震动；段落起点不得早于上一段末端）。
let VIEW_POINT_SEGMENT_BAR_HEIGHT_DP: Float = 15
let VIEW_POINT_SEGMENT_LABEL_FONT_SP: Float = 10
let VIEW_POINT_SEGMENT_BAR_BG_HEX: UInt32 = 0xFF757575
let VIEW_POINT_SEGMENT_BAR_BG_ALPHA: Float = 0.45
let VIEW_POINT_SEGMENT_TINT_ALPHA: Float = 0.22
let VIEW_POINT_SEGMENT_COMPLETED_ALPHA: Float = 0.48
let VIEW_POINT_SEGMENT_ACTIVE_FILL_ALPHA: Float = 0.74
let VIEW_POINT_SEGMENT_PLAYHEAD_ALPHA: Float = 0.92
let VIEW_POINT_SEGMENT_UPCOMING_LABEL_ALPHA: Float = 0.80
let VIEW_POINT_SEGMENT_DIVIDER_ALPHA: Float = 0.60
let VIEW_POINT_SEGMENT_DIVIDER_GAP_DP: Float = 2
let VIEW_POINT_SEGMENT_DIVIDER_WIDTH_DP: Float = 1
let VIEW_POINT_SEGMENT_PLAYHEAD_WIDTH_DP: Float = 1.5

func shouldRenderViewPointSegmentBarSpec(segmentCount: Int, durationMs: Int64) -> Bool {
    segmentCount > 0 && durationMs > 0
}

func resolveViewPointSegmentTapFractionSpec(tapX: Float, width: Float) -> Float {
    guard width > 0 else { return 0 }
    return min(max(tapX / width, 0), 1)
}

func resolveViewPointSegmentTapMsSpec(tapX: Float, width: Float, durationMs: Int64) -> Int64 {
    guard durationMs > 0 else { return 0 }
    return Int64((Double(resolveViewPointSegmentTapFractionSpec(tapX: tapX, width: width)) * Double(durationMs)).rounded(.towardZero))
}

func resolveViewPointSegmentSpanXSpec(fromMs: Int64, toMs: Int64, previousEndX: Float, durationMs: Int64, width: Float) -> (startX: Float, endX: Float) {
    guard durationMs > 0, width > 0 else { return (0, 0) }
    let d = Double(durationMs)
    let startX = max(Double(previousEndX), min(max(Double(fromMs) / d, 0), 1) * Double(width))
    let endX = min(max(Double(toMs) / d, 0), 1) * Double(width)
    return (Float(startX), Float(endX))
}

func resolveViewPointSegmentLabelSpec(textWidth: Float, segmentWidth: Float, textHeight: Float, barHeight: Float) -> (scale: Float, drawLeft: Float, drawTop: Float) {
    guard textWidth > 0, segmentWidth > 0 else { return (1, 0, 0) }
    if textWidth > segmentWidth {
        let scale = segmentWidth / textWidth
        return (scale, 0, (barHeight - textHeight * scale) / 2)
    }
    return (1, (segmentWidth - textWidth) / 2, (barHeight - textHeight) / 2)
}

func resolveViewPointSegmentPlayheadXSpec(startX: Float, endX: Float, fillWidth: Float, playheadWidth: Float) -> Float {
    let headLeft = startX + fillWidth - playheadWidth * 0.5
    let upper = max(endX - playheadWidth, startX)
    return min(max(headLeft, startX), upper)
}

func resolveViewPointSegmentLabelAlphaSpec(isActive: Bool, fillFraction: Float) -> Float {
    (isActive || fillFraction >= 1) ? 1.0 : VIEW_POINT_SEGMENT_UPCOMING_LABEL_ALPHA
}