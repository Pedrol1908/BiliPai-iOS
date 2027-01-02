import Foundation

/// 上游 personal/MealtimeGachaSheet.kt 的 Swift 对照：饭点抽签弹层（默认筛选优先「饭点」若结果非空否则「全部」；筛选切换（值变化才触发菜单触感）后重建会话；抽下一张触发菜单触感；卡片横向拖动限幅 ±260px、超过 88dp 阈值换下一张否则弹回（阻尼 0.5/刚度中），位移驱动旋转 offset/48 钳 ±6°、透明度 1-|offset|/(阈值*3.2) 钳 0.65..1；卡片点击确认触感后关闭并播放；当前卡片变化时位移归零；换卡动画减少动效时仅淡入淡出，否则入场 scale 0.94、退场 scale 0.96；封面 16:9 底部 0.56 黑渐变、右下时长角标（时长<=0 显示「视频」）、左下风味标签（secondaryContainer 0.9）；空态 w14_gacha_empty_range 且非全部筛选可一键切全部 w14_gacha_switch_all；标题 w14_gacha_title 与副标题 w14_gacha_subtitle_fmt(sourceLabel)；标题行右侧显示 drawn/pool 计数；列表内边距 h16 v8 间距 12）。
let MEALTIME_GACHA_SWIPE_THRESHOLD_DP: Float = 88
let MEALTIME_GACHA_DRAG_LIMIT_PX: Float = 260
let MEALTIME_GACHA_ROTATION_DIVISOR: Float = 48
let MEALTIME_GACHA_MAX_ROTATION_DEG: Float = 6
let MEALTIME_GACHA_ALPHA_DECAY_FACTOR: Float = 3.2
let MEALTIME_GACHA_MIN_ALPHA: Float = 0.65
let MEALTIME_GACHA_SHEET_PADDING_H_DP: Float = 16
let MEALTIME_GACHA_SHEET_PADDING_V_DP: Float = 8
let MEALTIME_GACHA_SECTION_SPACING_DP: Float = 12
let MEALTIME_GACHA_FILTER_SPACING_DP: Float = 8
let MEALTIME_GACHA_HEADER_SPACING_DP: Float = 8
let MEALTIME_GACHA_ICON_DP: Float = 20
let MEALTIME_GACHA_EMPTY_PADDING_H_DP: Float = 20
let MEALTIME_GACHA_EMPTY_PADDING_V_DP: Float = 28
let MEALTIME_GACHA_EMPTY_SPACING_DP: Float = 10
let MEALTIME_GACHA_COVER_ASPECT_RATIO: Float = 16.0 / 9.0
let MEALTIME_GACHA_COVER_SCRIM_ALPHA: Float = 0.56
let MEALTIME_GACHA_BADGE_INSET_DP: Float = 10
let MEALTIME_GACHA_BADGE_PADDING_H_DP: Float = 8
let MEALTIME_GACHA_BADGE_PADDING_V_DP: Float = 3
let MEALTIME_GACHA_DURATION_BADGE_ALPHA: Float = 0.58
let MEALTIME_GACHA_FLAVOR_BADGE_ALPHA: Float = 0.9
let MEALTIME_GACHA_CONTENT_PADDING_H_DP: Float = 14
let MEALTIME_GACHA_CONTENT_PADDING_V_DP: Float = 12
let MEALTIME_GACHA_ENTER_SCALE: Float = 0.94
let MEALTIME_GACHA_EXIT_SCALE: Float = 0.96
let MEALTIME_GACHA_TITLE_RESOURCE = "w14_gacha_title"
let MEALTIME_GACHA_SUBTITLE_FMT = "w14_gacha_subtitle_fmt"
let MEALTIME_GACHA_EMPTY_RANGE_RESOURCE = "w14_gacha_empty_range"
let MEALTIME_GACHA_SWITCH_ALL_RESOURCE = "w14_gacha_switch_all"
let MEALTIME_GACHA_VIDEO_FALLBACK_RESOURCE = "w14_video"

func resolveMealtimeDefaultFilterSpec(mealTimeCandidateCount: Int) -> String {
    mealTimeCandidateCount > 0 ? "MEALTIME" : "ALL"
}

func shouldRedrawMealtimeOnFilterChangeSpec(selectedFilter: String, option: String) -> Bool {
    selectedFilter != option
}

func resolveMealtimeDragOffsetXSpec(current: Float, dragAmount: Float) -> Float {
    min(max(current + dragAmount, -MEALTIME_GACHA_DRAG_LIMIT_PX), MEALTIME_GACHA_DRAG_LIMIT_PX)
}

func shouldAdvanceMealtimeGachaSpec(finalOffsetPx: Float, thresholdPx: Float) -> Bool {
    abs(finalOffsetPx) >= thresholdPx
}

func resolveMealtimeCardRotationDegSpec(offsetX: Float) -> Float {
    min(max(offsetX / MEALTIME_GACHA_ROTATION_DIVISOR, -MEALTIME_GACHA_MAX_ROTATION_DEG), MEALTIME_GACHA_MAX_ROTATION_DEG)
}

func resolveMealtimeCardAlphaSpec(offsetX: Float, thresholdPx: Float) -> Float {
    let raw = 1 - abs(offsetX) / (thresholdPx * MEALTIME_GACHA_ALPHA_DECAY_FACTOR)
    return min(max(raw, MEALTIME_GACHA_MIN_ALPHA), 1)
}

func resolveMealtimeDurationBadgeTextSpec(durationSec: Int, formatted: String, fallback: String) -> String {
    durationSec > 0 ? formatted : fallback
}

func resolveMealtimeEnterScaleSpec(reduceMotion: Bool) -> Float {
    reduceMotion ? 1 : MEALTIME_GACHA_ENTER_SCALE
}

func resolveMealtimeExitScaleSpec(reduceMotion: Bool) -> Float {
    reduceMotion ? 1 : MEALTIME_GACHA_EXIT_SCALE
}

func shouldShowMealtimeSwitchAllSpec(selectedFilter: String, candidatesEmpty: Bool) -> Bool {
    selectedFilter != "ALL" && !candidatesEmpty
}

func resolveMealtimeCounterTextSpec(drawnCount: Int, poolSize: Int) -> String? {
    poolSize > 0 ? "\(drawnCount)/\(poolSize)" : nil
}

func resolveMealtimeFilterChipLabelSpec(label: String, rangeHint: String) -> String {
    label + " · " + rangeHint
}

func shouldResetDragOffsetOnCardChangeSpec(currentBvidChanged: Bool) -> Bool {
    currentBvidChanged
}

func resolveMealtimeDragAlphaForReduceMotionSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}