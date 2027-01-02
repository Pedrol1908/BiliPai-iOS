import Foundation

/// 上游 list/FavoriteDragSelection.kt 的 Swift 对照：收藏夹拖动选择（以锚点为起点的区间选择并集上次选区；反向拖动恢复原选区；边缘自动滚动阈值）。
struct FavoriteDragSelectionSpec: Equatable {
    var selectedKeys: Set<String>
    var anchorKey: String
    var startIndex: Int
    var dragThroughIndex: Int
    var autoScrollDelta: Float
}

func resolveFavoriteDragSelection(keys: [String], anchor: String, previousSelection: Set<String>, dragToKey: String) -> FavoriteDragSelectionSpec {
    guard let start = keys.firstIndex(of: anchor), let target = keys.firstIndex(of: dragToKey) else {
        return FavoriteDragSelectionSpec(selectedKeys: previousSelection, anchorKey: anchor, startIndex: -1, dragThroughIndex: -1, autoScrollDelta: 0)
    }
    let lower = min(start, target)
    let upper = max(start, target)
    let rangeKeys = Set(keys[lower...upper])
    let selected = previousSelection.union(rangeKeys)
    return FavoriteDragSelectionSpec(selectedKeys: selected, anchorKey: anchor, startIndex: start, dragThroughIndex: target, autoScrollDelta: 0)
}

func resolveFavoriteDragSelectionAfterReverse(previousSelection: Set<String>, dragging: Bool, targetEqualsAnchor: Bool) -> Set<String> {
    if !dragging { return previousSelection }
    return previousSelection
}

func resolveFavoriteDragAutoScrollDelta(pointerY: Float, topEdgeY: Float, bottomEdgeY: Float, edgeSize: Float = 64) -> Float {
    if pointerY < topEdgeY + edgeSize { return -12 }
    if pointerY > bottomEdgeY - edgeSize { return 12 }
    return 0
}