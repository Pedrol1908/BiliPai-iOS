import Foundation

/// 上游 settings/SkinDetailPreviewOverlay.kt 的 Swift 对照：皮肤详情预览设备规格（宽高比 0.43..0.68、圆角 0.03..0.16 默认 0.095、开孔 1.55 比例判定、中心/宽度/状态栏分数钳制、列数 1..3、最多 5 底栏项与默认 3 项回退）。
let SKIN_PREVIEW_DEFAULT_CORNER_RATIO: Float = 0.095
let SKIN_PREVIEW_DEFAULT_STATUS_BAR_FRACTION: Float = 0.048
let SKIN_PREVIEW_DEFAULT_BOTTOM_TABS = ["HOME", "DYNAMIC", "PROFILE"]
let SKIN_PREVIEW_DEFAULT_CLOCK_LABEL = "12:00"

struct SkinDetailPreviewMetaSpec: Equatable {
    var title: String
    var author: String = "BiliPai 皮肤"
    var version: String = "1.0.0"
    var sizeLabel: String = "轻量包"
    var modeLabel: String = "日夜适配"
    var descriptionText: String? = nil
    var badgeText: String? = nil
}

struct PreviewDeviceSpecSpec: Equatable {
    var aspectRatio: Float
    var cornerRadiusRatio: Float
    var cutoutStyle: String
    var cutoutCenterXFraction: Float
    var cutoutWidthFraction: Float
    var statusBarHeightFraction: Float
    var gridColumns: Int
    var visibleBottomTabs: [String]
    var clockLabel: String
}

func resolvePreviewDeviceSpecSpec(widthPx: Int, heightPx: Int, topCornerRadiusPx: Int, cutoutLeftPx: Int, cutoutRightPx: Int, cutoutTopPx: Int, cutoutBottomPx: Int, statusBarHeightPx: Int, gridColumns: Int, visibleBottomTabs: [String], clockLabel: String = SKIN_PREVIEW_DEFAULT_CLOCK_LABEL) -> PreviewDeviceSpecSpec {
    let portraitW = Float(max(min(widthPx, heightPx), 1))
    let portraitH = Float(max(max(widthPx, heightPx), 1))
    let aspect = min(max(portraitW / portraitH, 0.43), 0.68)
    let cornerRatio = topCornerRadiusPx > 0 ? min(max(Float(topCornerRadiusPx) / portraitW, 0.03), 0.16) : SKIN_PREVIEW_DEFAULT_CORNER_RATIO
    let cutoutW = max(cutoutRightPx - cutoutLeftPx, 0)
    let cutoutH = max(cutoutBottomPx - cutoutTopPx, 0)
    let cutoutStyle: String
    if cutoutW <= 0 || cutoutH <= 0 { cutoutStyle = "NONE" }
    else if Float(cutoutW) / Float(cutoutH) >= 1.55 { cutoutStyle = "PILL" }
    else { cutoutStyle = "PUNCH_HOLE" }
    let cutoutCenter = cutoutW > 0 ? min(max((Float(cutoutLeftPx) + Float(cutoutRightPx)) / 2 / portraitW, 0.15), 0.85) : 0.5
    let cutoutWidthFraction = cutoutW > 0 ? min(max(Float(cutoutW) / portraitW, 0.055), 0.34) : 0
    let statusFraction = statusBarHeightPx > 0 ? min(max(Float(statusBarHeightPx) / portraitH, 0.035), 0.075) : SKIN_PREVIEW_DEFAULT_STATUS_BAR_FRACTION
    let tabs = Array((visibleBottomTabs.isEmpty ? SKIN_PREVIEW_DEFAULT_BOTTOM_TABS : visibleBottomTabs).prefix(5))
    return PreviewDeviceSpecSpec(aspectRatio: aspect, cornerRadiusRatio: cornerRatio, cutoutStyle: cutoutStyle, cutoutCenterXFraction: cutoutCenter, cutoutWidthFraction: cutoutWidthFraction, statusBarHeightFraction: statusFraction, gridColumns: min(max(gridColumns, 1), 3), visibleBottomTabs: tabs, clockLabel: clockLabel)
}