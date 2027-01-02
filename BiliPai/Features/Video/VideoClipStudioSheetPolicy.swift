import Foundation

/// 上游 video/clip/VideoClipStudioSheet.kt 的 Swift 对照：视频片段剪辑弹层（总时长超最小时长才有有效时长并可拖动；初始区间由 resolveInitialClipRange(position, total)；导出中禁用关闭、选择模式与滑杆；模式 MP4 需视频地址、M4A 需音频或视频地址；起点滑杆取 raw 后确保终点不短于起点+最短并归一；终点滑杆若早于起点+最短则起点回退到 max(终点-最短,0)，超最长则起点前移 max(终点-最长,0)，再归一；秒变化才触发 SEEK_TICK 触感；布局 h20 v12 间距 12、模式片间距 8 与内边距 12/10、进度文案 clamp 0..100；导出按钮启用条件 非导出 && 源有效 && 时长>=最短；已导出后改为系统分享（类型随模式、带 EXTRA_STREAM 与 clipData 标签、读权限标志与选择器、失败提示 w10b_system_share_open_failed）；导出取消提示 live_update_clip_cancelled_toast，失败文案 w10b_clip_export_failed_fmt 回退 w10b_clip_export_failed_default）。
let CLIP_SHEET_PADDING_H_DP: Float = 20
let CLIP_SHEET_PADDING_V_DP: Float = 12
let CLIP_SHEET_SECTION_SPACING_DP: Float = 12
let CLIP_SHEET_MODE_SPACING_DP: Float = 8
let CLIP_SHEET_MODE_PADDING_H_DP: Float = 12
let CLIP_SHEET_MODE_PADDING_V_DP: Float = 10
let CLIP_SHEET_PROGRESS_SPACING_DP: Float = 6
let CLIP_SHEET_BUTTON_SPACING_DP: Float = 10
let CLIP_SHEET_TITLE_SPACING_DP: Float = 2
let CLIP_SHEET_SLIDER_SPACING_DP: Float = 4
let CLIP_SHEET_MODE_MP4 = "MP4_VIDEO"
let CLIP_SHEET_MODE_M4A = "M4A_AUDIO"
let CLIP_SHEET_TITLE_RESOURCE = "w10b_clip_studio_title"
let CLIP_SHEET_CURRENT_VIDEO_RESOURCE = "w10b_current_video"
let CLIP_SHEET_START_FMT = "w10b_clip_start_fmt"
let CLIP_SHEET_END_FMT = "w10b_clip_end_fmt"
let CLIP_SHEET_DURATION_FMT = "w10b_clip_duration_fmt"
let CLIP_SHEET_TOO_SHORT_RESOURCE = "w10b_clip_too_short"
let CLIP_SHEET_EXPORTING_FMT = "w10b_clip_exporting_fmt"
let CLIP_SHEET_EXPORTED_DESC_RESOURCE = "w10b_clip_exported_desc"
let CLIP_SHEET_EXPORT_FAILED_FMT = "w10b_clip_export_failed_fmt"
let CLIP_SHEET_EXPORT_FAILED_DEFAULT_RESOURCE = "w10b_clip_export_failed_default"
let CLIP_SHEET_CLOSE_RESOURCE = "w10b_close"
let CLIP_SHEET_START_EXPORT_RESOURCE = "w10b_start_export"
let CLIP_SHEET_SHARE_NOW_RESOURCE = "w10b_share_now"
let CLIP_SHEET_RAW_LABEL_RESOURCE = "w10b_clip_raw_label"
let CLIP_SHEET_SHARE_TITLE_RESOURCE = "w10b_clip_share_title"
let CLIP_SHEET_SHARE_OPEN_FAILED_RESOURCE = "w10b_system_share_open_failed"
let CLIP_SHEET_CANCELLED_TOAST_RESOURCE = "live_update_clip_cancelled_toast"

func resolveClipSheetHasValidDurationSpec(totalDurationMs: Int64, minClipDurationMs: Int64) -> Bool {
    totalDurationMs > minClipDurationMs
}

func resolveClipSheetSourceValidSpec(mode: String, videoUrl: String, audioUrl: String) -> Bool {
    if mode == CLIP_SHEET_MODE_MP4 { return !videoUrl.trimmingCharacters(in: .whitespaces).isEmpty }
    if mode == CLIP_SHEET_MODE_M4A {
        return !audioUrl.trimmingCharacters(in: .whitespaces).isEmpty || !videoUrl.trimmingCharacters(in: .whitespaces).isEmpty
    }
    return false
}

func resolveClipSheetEndDragNextStartMs(endMs: Int64, startMs: Int64, minClipDurationMs: Int64, maxClipDurationMs: Int64) -> Int64 {
    if endMs < startMs + minClipDurationMs {
        return max(endMs - minClipDurationMs, 0)
    }
    if endMs - startMs > maxClipDurationMs {
        return max(endMs - maxClipDurationMs, 0)
    }
    return startMs
}

func resolveClipSheetStartDragNextEndMs(currentEndMs: Int64, nextStartMs: Int64, minClipDurationMs: Int64) -> Int64 {
    max(currentEndMs, nextStartMs + minClipDurationMs)
}

func shouldTriggerClipSeekHapticSpec(previousSecond: Int64, newSecond: Int64) -> Bool {
    previousSecond != newSecond
}

func shouldTriggerClipSeekHapticForStartSpec(previousHapticSec: Int64, nextStartMs: Int64) -> Bool {
    let sec = nextStartMs / 1000
    return sec != previousHapticSec
}

func resolveClipSheetProgressFractionSpec(progress: Int) -> Float {
    Float(min(max(progress, 0), 100)) / 100
}

func resolveClipSheetProgressPercentSpec(progress: Int) -> Int {
    min(max(progress, 0), 100)
}

func shouldEnableClipExportButtonSpec(exporting: Bool, hasValidSource: Bool, durationMs: Int64, minClipDurationMs: Int64) -> Bool {
    !exporting && hasValidSource && durationMs >= minClipDurationMs
}

func shouldShowShareButtonSpec(hasExportedUri: Bool) -> Bool {
    hasExportedUri
}

func shouldAllowClipSheetDismissSpec(exporting: Bool) -> Bool {
    !exporting
}

func resolveClipSheetMountedTitleSpec(videoTitle: String, fallback: String) -> String {
    videoTitle.trimmingCharacters(in: .whitespaces).isEmpty ? fallback : videoTitle
}

func resolveClipSheetExportErrorTextSpec(errorMessage: String?, formatted: String, fallback: String) -> String {
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? fallback : formatted
}

func resolveClipSheetModeSelectionActionSpec() -> String {
    "clearExportedAndError"
}

func resolveClipSheetShareMimeSpec(mode: String) -> String {
    mode == CLIP_SHEET_MODE_M4A ? "audio/mp4" : "video/mp4"
}