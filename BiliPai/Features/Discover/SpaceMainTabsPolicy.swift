import Foundation

/// 上游 space/SpaceMainTabsHost.kt 的 Swift 对照：空间主页 Tab 根节点同帧同步锚点（Lazy 网格滚动仅重排根节点，需根节点 onPlaced/onDetach 触发同级玻璃主栏重放）。
final class SpaceMainTabsSyncAnchorState {
    private(set) var measuredHeightPx: Int = 0
    private(set) var syncTriggerCount: Int = 0
    var railPlacementCallback: ((Int) -> Void)? = nil

    func updateMeasuredHeight(_ heightPx: Int) {
        measuredHeightPx = max(heightPx, 0)
    }

    func notifySlotChanged() {
        syncTriggerCount += 1
        railPlacementCallback?(measuredHeightPx)
    }

    func onAttached() { notifySlotChanged() }
    func onDetached() { syncTriggerCount += 1 }
}

func shouldSpaceMainTabsSyncFromItemRootPlacement() -> Bool { true }
func shouldSpaceMainTabsSyncWaitNextFrame() -> Bool { false }
func resolveSpaceMainTabsItemSyncModifierEnabled(hasAnchor: Bool) -> Bool { hasAnchor }