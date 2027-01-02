import Foundation

/// 上游 space/SpaceOpusWaterfallCard.kt 的 Swift 对照：空间图文瀑布流卡（封面比例、标题/摘要行数、底部统计、文字阴影遮罩与无障碍描述）。
struct SpaceOpusWaterfallCardSpec: Equatable {
    var opusId: String
    var title: String
    var coverUrl: String?
    var coverAspectRatio: Float
    var titleMaxLines: Int = 2
    var usesTextShadow: Bool = true
    var usesOverlayGradient: Bool = true
    var contentDescription: String
}

func resolveSpaceOpusWaterfallCardSpec(opusId: String, title: String, coverUrl: String?, coverWidth: Int, coverHeight: Int) -> SpaceOpusWaterfallCardSpec {
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let ratio: Float = (coverWidth > 0 && coverHeight > 0) ? Float(coverWidth) / Float(coverHeight) : 3.0 / 4.0
    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return SpaceOpusWaterfallCardSpec(opusId: opusId, title: cleanTitle, coverUrl: url.isEmpty ? nil : url, coverAspectRatio: ratio, contentDescription: cleanTitle.isEmpty ? "图文动态" : cleanTitle)
}

func shouldShowSpaceOpusCoverPlaceholder(hasCoverUrl: Bool) -> Bool { !hasCoverUrl }