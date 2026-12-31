import Foundation

/// 上游 HorizontalVideoCardLayoutPolicy.kt 的 Swift 对照：横向视频卡封面/行高/最小高度与比例计算。
let HORIZONTAL_VIDEO_CARD_COVER_ASPECT_RATIO: Float = 16.0 / 9.0
let HORIZONTAL_VIDEO_CARD_COVER_WIDTH_DP: Float = 140
let HORIZONTAL_PLAIN_COVER_MAX_HEIGHT_DP: Float = 92
let HORIZONTAL_CARD_COVER_MAX_HEIGHT_DP: Float = 138
let WIDE_LIST_COVER_MAX_WIDTH_DP: Float = 220
let HORIZONTAL_VIDEO_CARD_COVER_INFO_GAP_DP: Float = 10
let HORIZONTAL_VIDEO_CARD_MIN_HEIGHT_DP: Float = 90
let HORIZONTAL_VIDEO_CARD_INFO_PADDING_DP: Float = 8
let HORIZONTAL_VIDEO_CARD_INFO_SPACING_DP: Float = 4
let HORIZONTAL_VIDEO_CARD_VERTICAL_PADDING_DP: Float = 5
let HORIZONTAL_VIDEO_CARD_ACTION_INSET_DP: Float = 4
let HORIZONTAL_VIDEO_STAT_ROW_SPACING_DP: Float = 8
let HORIZONTAL_VIDEO_STAT_WRAP_SPACING_DP: Float = 2
let HORIZONTAL_VIDEO_STAT_ICON_SIZE_DP: Float = 13
let HORIZONTAL_VIDEO_STAT_ICON_TEXT_GAP_DP: Float = 2

func resolveHorizontalVideoCoverWidthDp(availableWidthDp: Float, coverAspectRatio: Float = HORIZONTAL_VIDEO_CARD_COVER_ASPECT_RATIO) -> Float {
    let safeRatio = max(coverAspectRatio, 1)
    let fraction = 0.55 - 0.10 * min(max((availableWidthDp - 320) / 160, 0), 1)
    return min(availableWidthDp * fraction, WIDE_LIST_COVER_MAX_WIDTH_DP, HORIZONTAL_CARD_COVER_MAX_HEIGHT_DP * safeRatio)
}

func resolvePlainHorizontalVideoCoverWidthDp(availableWidthDp: Float, coverAspectRatio: Float = HORIZONTAL_VIDEO_CARD_COVER_ASPECT_RATIO) -> Float {
    let width = max(availableWidthDp, 0)
    let safeRatio = max(coverAspectRatio, 1)
    let fraction = 0.55 - 0.10 * min(max((width - 320) / 160, 0), 1)
    return min(HORIZONTAL_VIDEO_CARD_COVER_WIDTH_DP, HORIZONTAL_PLAIN_COVER_MAX_HEIGHT_DP * safeRatio, width * fraction, max(width - HORIZONTAL_VIDEO_CARD_COVER_INFO_GAP_DP, 0))
}

func resolveHorizontalVideoCardAspectRatio(explicitAspectRatio: Float?, globalAspectRatio: Float, allowPortraitCover: Bool = false) -> Float {
    let requested = explicitAspectRatio ?? globalAspectRatio
    if requested.isFinite && (allowPortraitCover ? requested > 0 : requested > 1) { return requested }
    return HORIZONTAL_VIDEO_CARD_COVER_ASPECT_RATIO
}

func resolveHorizontalVideoCoverHeightDp(coverWidthDp: Float = HORIZONTAL_VIDEO_CARD_COVER_WIDTH_DP, coverAspectRatio: Float = HORIZONTAL_VIDEO_CARD_COVER_ASPECT_RATIO) -> Float {
    let safeRatio = max(coverAspectRatio, 1)
    return coverWidthDp / safeRatio
}

func resolveHorizontalVideoCardMinimumHeightDp(fontScale: Float, coverAspectRatio: Float = HORIZONTAL_VIDEO_CARD_COVER_ASPECT_RATIO) -> Float {
    let safeRatio = max(coverAspectRatio, 1)
    let effectiveCoverWidth = min(HORIZONTAL_VIDEO_CARD_COVER_WIDTH_DP, HORIZONTAL_PLAIN_COVER_MAX_HEIGHT_DP * safeRatio)
    return max(resolveHorizontalVideoCoverHeightDp(coverWidthDp: effectiveCoverWidth, coverAspectRatio: safeRatio), HORIZONTAL_VIDEO_CARD_MIN_HEIGHT_DP * max(fontScale, 1))
}