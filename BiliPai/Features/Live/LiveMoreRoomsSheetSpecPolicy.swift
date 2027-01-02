import Foundation

/// 上游 live/components/LiveMoreRoomsSheet.kt 的 Swift 对照：直播间更多房间弹层（面板高度横屏 0.92/竖屏 0.70 屏高；按当前房间+父分区+分区重置重试计数与状态；父分区>0 先取同分区二屏房间过滤当前房间，空或失败再回退推荐直播过滤当前房间；标题按分区名选择 w12_live_area_more_rooms_fmt 或 w12_live_more_rooms；列表 16/8 内边距 10 间距、roomid 键；行封面 136dp 16:9 圆角 10dp、观看数角标黑底 0.58、标题空回退主播名 2 行省略、列最小高 76dp；空态三分支与重试文案）。
let LIVE_MORE_ROOMS_HEIGHT_LANDSCAPE_FRACTION: Float = 0.92
let LIVE_MORE_ROOMS_HEIGHT_PORTRAIT_FRACTION: Float = 0.70
let LIVE_MORE_ROOMS_TITLE_PADDING_H_DP: Float = 16
let LIVE_MORE_ROOMS_TITLE_PADDING_V_DP: Float = 12
let LIVE_MORE_ROOMS_LIST_PADDING_H_DP: Float = 16
let LIVE_MORE_ROOMS_LIST_PADDING_V_DP: Float = 8
let LIVE_MORE_ROOMS_LIST_SPACING_DP: Float = 10
let LIVE_MORE_ROOMS_COVER_WIDTH_DP: Float = 136
let LIVE_MORE_ROOMS_COVER_ASPECT_RATIO: Float = 16.0 / 9.0
let LIVE_MORE_ROOMS_COVER_CORNER_RADIUS_DP: Float = 10
let LIVE_MORE_ROOMS_COVER_BG_ALPHA: Float = 0.2
let LIVE_MORE_ROOMS_BADGE_ALPHA: Float = 0.58
let LIVE_MORE_ROOMS_BADGE_CORNER_RADIUS_DP: Float = 6
let LIVE_MORE_ROOMS_BADGE_PADDING_H_DP: Float = 5
let LIVE_MORE_ROOMS_BADGE_PADDING_V_DP: Float = 2
let LIVE_MORE_ROOMS_BADGE_INSET_DP: Float = 6
let LIVE_MORE_ROOMS_ROW_PADDING_V_DP: Float = 4
let LIVE_MORE_ROOMS_COLUMN_MIN_HEIGHT_DP: Float = 76
let LIVE_MORE_ROOMS_EMPTY_PADDING_DP: Float = 24
let LIVE_MORE_ROOMS_EMPTY_SPACER_DP: Float = 8
let LIVE_MORE_ROOMS_TITLE_RESOURCE = "w12_live_more_rooms"
let LIVE_MORE_ROOMS_TITLE_FMT_RESOURCE = "w12_live_area_more_rooms_fmt"
let LIVE_MORE_ROOMS_LOADING_RESOURCE = "w12_loading"
let LIVE_MORE_ROOMS_LOAD_FAILED_RESOURCE = "w12_live_more_rooms_load_failed"
let LIVE_MORE_ROOMS_RELOAD_RESOURCE = "w12_reload"
let LIVE_MORE_ROOMS_EMPTY_RESOURCE = "w12_live_no_more_rooms"
let LIVE_MORE_ROOMS_REFRESH_RESOURCE = "w12_refresh"

func resolveLiveMoreRoomsPanelHeightDpSpec(screenHeightDp: Float, isLandscape: Bool) -> Float {
    screenHeightDp * (isLandscape ? LIVE_MORE_ROOMS_HEIGHT_LANDSCAPE_FRACTION : LIVE_MORE_ROOMS_HEIGHT_PORTRAIT_FRACTION)
}

func resolveLiveMoreRoomsTitleResourceSpec(areaName: String?) -> String {
    if let name = areaName, !name.trimmingCharacters(in: .whitespaces).isEmpty {
        return LIVE_MORE_ROOMS_TITLE_FMT_RESOURCE
    }
    return LIVE_MORE_ROOMS_TITLE_RESOURCE
}

func shouldQueryParentAreaRoomsSpec(parentAreaId: Int64) -> Bool {
    parentAreaId > 0
}

func resolveLiveMoreRoomsBodyKindSpec(roomCount: Int, loading: Bool, failed: Bool) -> String {
    if roomCount == 0 && loading { return "loading" }
    if roomCount == 0 && failed { return "failed" }
    if roomCount == 0 { return "empty" }
    return "list"
}

func resolveLiveMoreRoomsViewerTextSpec(watchedSmall: String?, watchedLarge: String?, formattedCount: String) -> String {
    if let small = watchedSmall, !small.trimmingCharacters(in: .whitespaces).isEmpty { return small }
    if let large = watchedLarge, !large.trimmingCharacters(in: .whitespaces).isEmpty { return large }
    return formattedCount == "-" ? "" : formattedCount
}

func resolveLiveMoreRoomsAreaLabelSpec(areaName: String, parentName: String) -> String {
    areaName.trimmingCharacters(in: .whitespaces).isEmpty ? parentName : areaName
}

func resolveLiveMoreRoomsRowTitleSpec(title: String, uname: String) -> String {
    title.trimmingCharacters(in: .whitespaces).isEmpty ? uname : title
}

func resolveLiveMoreRoomsCoverHeightDpSpec(width: Float) -> Float {
    width / LIVE_MORE_ROOMS_COVER_ASPECT_RATIO
}

func resolveLiveMoreRoomsFailureFlagSpec(isEmptyAfterFailure: Bool) -> Bool {
    isEmptyAfterFailure
}

func resolveLiveMoreRoomsListSpacingDpSpec() -> Float {
    LIVE_MORE_ROOMS_LIST_SPACING_DP
}