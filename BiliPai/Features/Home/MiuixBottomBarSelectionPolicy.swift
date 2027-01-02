import Foundation

/// 上游 home/components/MiuixBottomBarSelection.kt 的 Swift 对照：Miuix 底栏拖动选择（选中项、横向拖动接管条件、RTL 方向、松手提交选中与高亮移动）。
struct MiuixBottomBarSelectionSpec: Equatable {
    var selectedIndex: Int
    var itemCount: Int
    var isRtl: Bool
    var isDragging: Bool
    var highlightCenterFraction: Float
    var canDragSelect: Bool
}

func shouldEngageMiuixBottomBarHorizontalDrag(dragX: Float, dragY: Float, touchSlop: Float) -> Bool {
    abs(dragX) > max(touchSlop, 0) && abs(dragX) > abs(dragY)
}

func resolveMiuixBottomBarDragSelectionIndex(selectedIndex: Int, dragFraction: Float, itemCount: Int, isRtl: Bool) -> Int {
    guard itemCount > 0 else { return 0 }
    let direction: Float = isRtl ? 1 : 1
    let raw = Float(selectedIndex) + dragFraction * direction * Float(itemCount)
    return min(max(Int(raw.rounded(.down)), 0), itemCount - 1)
}

func resolveMiuixBottomBarSelectionSpec(selectedIndex: Int, itemCount: Int, isRtl: Bool, isDragging: Bool) -> MiuixBottomBarSelectionSpec {
    let count = max(itemCount, 1)
    let index = min(max(selectedIndex, 0), count - 1)
    let center = (Float(index) + 0.5) / Float(count)
    return MiuixBottomBarSelectionSpec(selectedIndex: index, itemCount: itemCount, isRtl: isRtl, isDragging: isDragging, highlightCenterFraction: center, canDragSelect: itemCount > 1)
}