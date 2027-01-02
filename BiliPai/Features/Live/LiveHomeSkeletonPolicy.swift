import Foundation

/// 上游 live/LiveHomeSkeleton.kt 的 Swift 对照：直播首页骨架卡数（按实际可用宽高、列数与封面比例铺满视口，与真实列表同几何）。
struct LiveSkeletonLayout: Equatable {
    var cardCount: Int
    var columns: Int
    var coverAspectRatio: Float = 16.0 / 9.0
}

func resolveLiveSkeletonLayout(availableWidthDp: Float, availableHeightDp: Float, minCardWidthDp: Float = 170) -> LiveSkeletonLayout {
    let width = max(availableWidthDp, 1)
    let height = max(availableHeightDp, 1)
    let columns = max(Int(width / max(minCardWidthDp, 1)), 1)
    let cardWidth = width / Float(columns)
    let coverHeight = cardWidth * 9.0 / 16.0
    let infoHeight: Float = 56
    let rowHeight = max(coverHeight + infoHeight, 1)
    let rows = max(Int(ceil(height / rowHeight)), 1)
    return LiveSkeletonLayout(cardCount: rows * columns, columns: columns)
}

func shouldUseStaticLiveHomeSkeleton() -> Bool { true }