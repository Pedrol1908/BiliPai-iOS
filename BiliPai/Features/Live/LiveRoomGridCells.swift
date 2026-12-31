import Foundation
import CoreGraphics

/// 上游 LiveRoomGridCells.kt 的 Swift 对照：直播房间网格按可用宽度计算列数与每列宽度。
struct LiveRoomGridCells: Equatable {
    let maxCardWidth: CGFloat

    init(maxCardWidth: CGFloat = 240) {
        self.maxCardWidth = maxCardWidth
    }

    func calculateColumnCount(availableSize: CGFloat, spacing: CGFloat) -> Int {
        let width = max(availableSize, 0)
        let denominator = max(maxCardWidth, 1) + spacing
        guard denominator > 0 else { return 1 }
        let raw = ceil(max(width - spacing, 1) / denominator)
        return max(Int(raw), 1)
    }

    func calculateCrossAxisCellSizes(availableSize: CGFloat, spacing: CGFloat) -> [CGFloat] {
        let width = max(availableSize, 0)
        let columns = calculateColumnCount(availableSize: width, spacing: spacing)
        let usable = max(width - spacing * CGFloat(columns - 1), 0)
        let base = floor(usable / CGFloat(columns))
        let remainder = usable - base * CGFloat(columns)
        return (0..<columns).map { index in
            base + (CGFloat(index) < remainder ? 1 : 0)
        }
    }
}
