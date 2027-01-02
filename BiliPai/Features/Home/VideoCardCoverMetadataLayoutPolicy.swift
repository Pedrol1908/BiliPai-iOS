import Foundation

/// 上游 home/components/cards/VideoCardCoverMetadataLayout.kt 的 Swift 对照：封面元数据布局（先测量统计真实宽度决定单行或两行；时长靠右或下移；窄卡不重叠）。
struct VideoCardCoverMetadataLayoutSpec: Equatable {
    var singleRow: Bool
    var durationAtEnd: Bool
    var keepsStatsAtBottom: Bool
    var statsOffsetY: Float
    var durationOffsetY: Float
}

func resolveVideoCardCoverMetadataLayoutSpec(containerWidthPx: Float, statsWidthPx: Float, durationWidthPx: Float, gapPx: Float, durationAtEnd: Bool, keepStatsAtBottom: Bool) -> VideoCardCoverMetadataLayoutSpec {
    let needed = max(statsWidthPx, 0) + max(durationWidthPx, 0) + max(gapPx, 0)
    let singleRow = durationAtEnd && needed <= max(containerWidthPx, 0)
    return VideoCardCoverMetadataLayoutSpec(singleRow: singleRow, durationAtEnd: durationAtEnd, keepsStatsAtBottom: keepStatsAtBottom, statsOffsetY: singleRow ? 0 : -24, durationOffsetY: singleRow ? 0 : 24)
}

func shouldWrapCoverMetadataIntoTwoRows(requiredWidthPx: Float, availableWidthPx: Float) -> Bool { requiredWidthPx > availableWidthPx }