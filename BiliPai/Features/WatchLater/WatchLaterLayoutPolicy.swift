import Foundation
import CoreGraphics

/// 上游 WatchLaterLayoutPolicy.kt 的 Swift 对照：列表最大宽度与自适应列数。
enum WatchLaterLayoutPolicy {
    static let listMaxWidth: CGFloat = 480
    static let horizontalSpacing: CGFloat = 12

    static func resolveColumnCount(availableWidth: CGFloat, horizontalSpacing: CGFloat = horizontalSpacing) -> Int {
        guard availableWidth > 0 else { return 1 }
        let safeSpacing = max(horizontalSpacing, 0)
        let raw = (availableWidth + safeSpacing) / (listMaxWidth + safeSpacing)
        return max(Int(ceil(raw)), 1)
    }
}
