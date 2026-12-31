import Foundation

/// 上游 PersonalListLayoutPolicy.kt 的 Swift 对照：个人列表默认列数/宽屏列数/项宽与最小高度。
let PERSONAL_LIST_MAX_ITEM_WIDTH_DP: Float = 480
let PERSONAL_LIST_BASE_MIN_HEIGHT_DP: Float = 90
let PERSONAL_LIST_HORIZONTAL_COVER_ASPECT_RATIO = HORIZONTAL_VIDEO_CARD_COVER_ASPECT_RATIO
let PERSONAL_LIST_HORIZONTAL_COVER_WIDTH_DP = HORIZONTAL_VIDEO_CARD_COVER_WIDTH_DP
let PERSONAL_LIST_POSTER_ASPECT_RATIO: Float = 3.0 / 4.0

enum PersonalListLayoutPolicy {
    static func resolvePersonalListDefaultColumns(contentWidthDp: Int, compactColumns: Int, cardWidthPreset: HomeFeedCardWidthPreset, widthSizeClass: WindowWidthSizeClass) -> Int {
        if widthSizeClass == .compact { return compactColumns }
        return HomeFeedGridPolicy.resolveHomeFeedGridColumns(contentWidthDp: contentWidthDp, displayMode: 0, fixedColumnCount: 0, cardWidthPreset: cardWidthPreset, widthSizeClass: widthSizeClass)
    }

    static func resolvePersonalListColumnCount(availableWidthDp: Float, horizontalSpacingDp: Float = 12) -> Int {
        if availableWidthDp <= 0 { return 1 }
        let safeSpacing = max(horizontalSpacingDp, 0)
        return max(Int(ceil((availableWidthDp + safeSpacing) / (PERSONAL_LIST_MAX_ITEM_WIDTH_DP + safeSpacing))), 1)
    }

    static func resolvePersonalListItemWidthDp(availableWidthDp: Float, columnCount: Int, horizontalSpacingDp: Float = 12) -> Float {
        let safeColumns = max(columnCount, 1)
        let totalSpacing = max(horizontalSpacingDp, 0) * Float(safeColumns - 1)
        return max((availableWidthDp - totalSpacing) / Float(safeColumns), 0)
    }

    static func resolvePersonalMediaCardMinHeightDp(fontScale: Float, coverAspectRatio: Float = PERSONAL_LIST_HORIZONTAL_COVER_ASPECT_RATIO) -> Float {
        resolveHorizontalVideoCardMinimumHeightDp(fontScale: fontScale, coverAspectRatio: coverAspectRatio)
    }
}

func resolvePersonalListColumnCount(availableWidthDp: Float, horizontalSpacingDp: Float = 12) -> Int {
    PersonalListLayoutPolicy.resolvePersonalListColumnCount(availableWidthDp: availableWidthDp, horizontalSpacingDp: horizontalSpacingDp)
}