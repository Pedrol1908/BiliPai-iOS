import Foundation

/// 上游 live/components/LiveRoomSheetHost.kt 的 Swift 对照：直播间设置/信息弹层（横屏或屏宽≥600dp 走右侧 SideSheet，否则底部弹层 null）。
let LIVE_ROOM_SIDE_SHEET_MIN_WIDTH_DP = 600

func resolveLiveRoomSheetPresentationSpec(isLandscape: Bool, screenWidthDp: Int) -> String? {
    (isLandscape || screenWidthDp >= LIVE_ROOM_SIDE_SHEET_MIN_WIDTH_DP) ? "SideSheet" : nil
}