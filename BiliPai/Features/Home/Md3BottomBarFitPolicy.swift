import Foundation

/// 上游 Md3BottomBarFitPolicy.kt 的 Swift 对照：MD3 悬浮导航栏按可用宽度收留白/选中文字，保留 48dp 按钮。
struct Md3BottomBarFit: Equatable {
    let showSelectedLabel: Bool
    let horizontalPaddingDp: Float
    let spacingDp: Float
}

enum Md3BottomBarFitPolicy {
    static func resolveMd3BottomBarFit(availableWidthDp: Float, itemCount: Int, selectedLabelWidthDp: Float?) -> Md3BottomBarFit {
        let count = Float(max(itemCount, 1))
        let buttonsWidth = count * 48
        let labelExtra = selectedLabelWidthDp.map { max($0, 0) + 16 } ?? 0
        let hasLabel = selectedLabelWidthDp != nil
        if availableWidthDp >= buttonsWidth + labelExtra + 24 + (count - 1) * 8 {
            return Md3BottomBarFit(showSelectedLabel: hasLabel, horizontalPaddingDp: 12, spacingDp: 8)
        }
        if hasLabel && availableWidthDp >= buttonsWidth + labelExtra + 8 {
            let spacing = min(max((availableWidthDp - buttonsWidth - labelExtra - 8) / max(count - 1, 1), 0), 8)
            return Md3BottomBarFit(showSelectedLabel: true, horizontalPaddingDp: 4, spacingDp: spacing)
        }
        let padding = min(max((availableWidthDp - buttonsWidth) / 2, 0), 4)
        let spacing = min(max((availableWidthDp - buttonsWidth - padding * 2) / max(count - 1, 1), 0), 8)
        return Md3BottomBarFit(showSelectedLabel: false, horizontalPaddingDp: padding, spacingDp: spacing)
    }
}