import Foundation

/// 上游 list/PersonalRecapUpsScreen.kt 的 Swift 对照：回顾 UP 主榜页（以 (window, stats) 初始化 ViewModel；排序 = sortPersonalRecapUps(topUps, sortOrder)；标题 w13_recap_recent_favorites、返回 w13_back；内容限宽单列、时间窗选择器左右 16dp、排序片横滚间距 8dp 且最小高 48dp；排序模糊过渡 sortKey=sortOrder、scopeKey=window、descending 仅 ESTIMATED_DURATION；滚动状态按 window.name:sortOrder.name 分存；列表内边距 16dp 间距 10dp；错误/加载/摘要/空/条目五段：摘要含窗口名、w13_recap_ups_header_fmt(videoCount, topUps.size)、按时长或次数说明、时长为 0 提示 w13_recap_ups_zero_duration、可能不完整提示 w13_recap_ups_partial_note；空态按 videoCount==0 区分无视频/无 UP 主；条目 排名从 1、行内边距 12/14 间距 12、头像 44dp 圆形缺省人形 24dp、标题 2 行、副文案 w13_recap_up_videos_fmt + 可选占比百分比）。
let RECAP_UPS_LIST_PADDING_DP: Float = 16
let RECAP_UPS_LIST_SPACING_DP: Float = 10
let RECAP_UPS_CHIP_MIN_HEIGHT_DP: Float = 48
let RECAP_UPS_CHIP_SPACING_DP: Float = 8
let RECAP_UPS_ROW_PADDING_H_DP: Float = 12
let RECAP_UPS_ROW_PADDING_V_DP: Float = 14
let RECAP_UPS_ROW_SPACING_DP: Float = 12
let RECAP_UPS_AVATAR_SIZE_DP: Float = 44
let RECAP_UPS_AVATAR_ICON_DP: Float = 24
let RECAP_UPS_COLUMN_SPACING_DP: Float = 4
let RECAP_UPS_SUMMARY_SPACING_DP: Float = 6
let RECAP_UPS_TITLE_RESOURCE = "w13_recap_recent_favorites"
let RECAP_UPS_BACK_RESOURCE = "w13_back"
let RECAP_UPS_LOAD_FAILED_FMT = "w13_recap_ups_load_failed_fmt"
let RECAP_UPS_RETRY_RESOURCE = "w13_retry"
let RECAP_UPS_LOADING_FMT = "w13_recap_ups_loading_fmt"
let RECAP_UPS_HEADER_FMT = "w13_recap_ups_header_fmt"
let RECAP_UPS_NOTE_COUNT_RESOURCE = "w13_recap_ups_note_count"
let RECAP_UPS_NOTE_DURATION_RESOURCE = "w13_recap_ups_note_duration"
let RECAP_UPS_ZERO_DURATION_RESOURCE = "w13_recap_ups_zero_duration"
let RECAP_UPS_PARTIAL_NOTE_RESOURCE = "w13_recap_ups_partial_note"
let RECAP_UPS_EMPTY_NO_VIDEOS_RESOURCE = "w13_recap_ups_empty_no_videos"
let RECAP_UPS_EMPTY_NO_UPS_RESOURCE = "w13_recap_ups_empty_no_ups"
let RECAP_UPS_UP_VIDEOS_FMT = "w13_recap_up_videos_fmt"
let RECAP_UPS_OPEN_UP_CD_FMT = "w13_recap_open_up_cd_fmt"

func resolveRecapUpsScrollStateKeySpec(windowName: String, sortOrderName: String) -> String {
    "\(windowName):\(sortOrderName)"
}

func resolveRecapUpsSortBlurScopeKeySpec(windowName: String) -> String {
    windowName
}

func resolveRecapUpsSortBlurDescendingSpec(sortOrderKey: String) -> Bool {
    sortOrderKey == "ESTIMATED_DURATION"
}

func resolveRecapUpsBodyKindSpec(hasError: Bool, statsPresent: Bool) -> String {
    if hasError { return "error" }
    if !statsPresent { return "loading" }
    return "content"
}

func resolveRecapUpsNoteResourceSpec(sortOrderKey: String) -> String {
    sortOrderKey == "VIDEO_COUNT" ? RECAP_UPS_NOTE_COUNT_RESOURCE : RECAP_UPS_NOTE_DURATION_RESOURCE
}

func shouldShowRecapUpsZeroDurationNoteSpec(sortOrderKey: String, totalDurationSec: Int64) -> Bool {
    sortOrderKey == "ESTIMATED_DURATION" && totalDurationSec == 0
}

func resolveRecapUpsEmptyResourceSpec(videoCount: Int) -> String {
    videoCount == 0 ? RECAP_UPS_EMPTY_NO_VIDEOS_RESOURCE : RECAP_UPS_EMPTY_NO_UPS_RESOURCE
}

func resolveRecapUpsSubtitleSpec(watchCount: Int, share: Float?, shareLabel: String) -> String {
    let base = "已看 \(watchCount) 个视频"
    guard let s = share else { return base }
    let pct = Int((s * 100).rounded())
    return base + " · \(shareLabel) \(pct)%"
}

func resolveRecapUpsRankSpec(index: Int) -> Int {
    index + 1
}

func resolveRecapUpsAvatarKindSpec(face: String) -> String {
    face.trimmingCharacters(in: .whitespaces).isEmpty ? "placeholder" : "remote"
}

func resolveRecapUpsSharePercentSpec(share: Float) -> Int {
    Int((share * 100).rounded())
}