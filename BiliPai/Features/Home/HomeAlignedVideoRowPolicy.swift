import Foundation

/// 上游 home/HomeAlignedVideoRow.kt 的 Swift 对照：首页对齐视频行（等高才测量固有尺寸；槽宽按列数/条目数分配，余数从前往后 +1px）。
struct HomeAlignedVideoRowLayout: Equatable {
    var slotWidthsPx: [Int]
    var measuresIntrinsics: Bool
    var remainsSingleLazyInterval: Bool = true
}

func shouldMeasureAlignedRowIntrinsics(itemCount: Int, equalizeHeights: Bool) -> Bool {
    equalizeHeights && itemCount > 1
}

func resolveAlignedRowSlotWidths(maxWidthPx: Int, gapPx: Int, columns: Int, itemCount: Int) -> [Int] {
    if itemCount <= 0 { return [] }
    let slotCount = max(1, max(columns, itemCount))
    let safeGap = max(gapPx, 0)
    let available = max(maxWidthPx - safeGap * (slotCount - 1), 0)
    let baseWidth = available / slotCount
    let remainder = available % slotCount
    return (0..<itemCount).map { baseWidth + ($0 < remainder ? 1 : 0) }
}

func resolveAlignedRowLayout(maxWidthPx: Int, gapPx: Int, columns: Int, itemCount: Int, equalizeHeights: Bool) -> HomeAlignedVideoRowLayout {
    HomeAlignedVideoRowLayout(slotWidthsPx: resolveAlignedRowSlotWidths(maxWidthPx: maxWidthPx, gapPx: gapPx, columns: columns, itemCount: itemCount), measuresIntrinsics: shouldMeasureAlignedRowIntrinsics(itemCount: itemCount, equalizeHeights: equalizeHeights))
}