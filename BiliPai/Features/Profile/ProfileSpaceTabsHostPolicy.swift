import Foundation

/// 上游 profile/ProfileSpaceTabsHost.kt 的 Swift 对照：个人页 Tab 锚点同轮测量复用（标签先测量，分页后测量直接使用标签实际高度，布局变化触发玻璃主栏重放）。
struct ProfileTabsAnchorState: Equatable {
    var tabHeightPx: Int = 0
    var rootTopPx: Float = 0
    var pageTopPxByIndex: [Int: Float] = [:]
}

func updateProfileTabsTabHeight(_ state: inout ProfileTabsAnchorState, heightPx: Int) -> Bool {
    let clamped = max(heightPx, 0)
    if state.tabHeightPx == clamped { return false }
    state.tabHeightPx = clamped
    return true
}

func resolveProfileTabsPageTopOffset(tabHeightPx: Int, pageIndex: Int, pageTopPxByIndex: [Int: Float]) -> Float {
    if let recorded = pageTopPxByIndex[pageIndex] { return recorded }
    return Float(pageIndex) * Float(max(tabHeightPx, 0))
}

func shouldInvalidateProfileTabsRailPlacementOnLayoutChanged() -> Bool { true }