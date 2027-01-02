import Foundation

/// 上游 video/share/VideoShareCardService.kt 的 Swift 对照：视频分享卡片排版（1080 宽、56 内边距、28 圆角、标题最多 3 行、136 二维码与各间距常量）。
let SHARE_CARD_WIDTH: Int = 1080
let SHARE_CARD_PADDING: Int = 56
let SHARE_CARD_CORNER_RADIUS: Float = 28
let SHARE_CARD_TITLE_MAX_LINES: Int = 3
let SHARE_CARD_TITLE_LINE_HEIGHT: Float = 64
let SHARE_CARD_TITLE_FIRST_BASELINE: Float = 48
let SHARE_CARD_META_BLOCK_HEIGHT: Int = 52
let SHARE_CARD_GAP_TITLE_META: Float = 18
let SHARE_CARD_GAP_META_COVER_WITH_META: Float = 28
let SHARE_CARD_GAP_META_COVER_WITHOUT_META: Float = 36
let SHARE_CARD_BOTTOM_PADDING: Float = 56
let SHARE_CARD_QR_SIZE: Int = 136

struct VideoShareCardLayoutSpec: Equatable {
    var width: Int
    var padding: Int
    var cornerRadius: Float
    var titleLineCount: Int
    var metaBlockHeight: Int
    var qrSize: Int
    var height: Int
}

func resolveVideoShareCardLayoutSpec(titleCharacterCount: Int, hasMeta: Bool, coverAspectRatio: Float = 16.0 / 9.0) -> VideoShareCardLayoutSpec {
    let lineCount = min(max((titleCharacterCount + 17) / 18, 1), SHARE_CARD_TITLE_MAX_LINES)
    let titleHeight = Float(lineCount) * SHARE_CARD_TITLE_LINE_HEIGHT
    let metaHeight = hasMeta ? Float(SHARE_CARD_META_BLOCK_HEIGHT) : 0
    let gap = hasMeta ? SHARE_CARD_GAP_META_COVER_WITH_META : SHARE_CARD_GAP_META_COVER_WITHOUT_META
    let contentWidth = Float(SHARE_CARD_WIDTH - SHARE_CARD_PADDING * 2)
    let coverHeight = contentWidth / max(coverAspectRatio, 0.1)
    let height = Int(Float(SHARE_CARD_PADDING) + titleHeight + SHARE_CARD_GAP_TITLE_META + metaHeight + gap + coverHeight + SHARE_CARD_BOTTOM_PADDING)
    return VideoShareCardLayoutSpec(width: SHARE_CARD_WIDTH, padding: SHARE_CARD_PADDING, cornerRadius: SHARE_CARD_CORNER_RADIUS, titleLineCount: lineCount, metaBlockHeight: SHARE_CARD_META_BLOCK_HEIGHT, qrSize: SHARE_CARD_QR_SIZE, height: max(height, 1))
}