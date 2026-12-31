import Foundation
import CoreGraphics

/// 上游 BottomBarSearchContentLayout.kt 的 Swift 对照：底栏搜索图标到输入框前缘的连续内边距。
enum BottomBarSearchContentLayout {
    static let minimumTouchTarget: CGFloat = 48

    static func resolveContentInset(progress: Float, expandedInset: CGFloat, maxWidth: CGFloat, iconWidth: CGFloat = minimumTouchTarget) -> CGFloat {
        let centeredInset = max(maxWidth - iconWidth, 0) / 2
        let amount = min(max(CGFloat(progress), 0), 1)
        let raw = centeredInset + (expandedInset - centeredInset) * amount
        return min(max(raw.rounded(), 0), max(maxWidth / 2, 0))
    }
}
