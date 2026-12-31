import Foundation

/// 上游 video/ui/overlay/TabletopDetailControls.kt 的 Swift 对照：桌面态下屏高度足够容纳最小下屏高度 + 控制栏高度且非伴随分栏时才停靠控制栏。
func shouldDockTabletopDetailControls(posture: AppFoldPosture, lowerHeightDp: Int, companionPane: Bool, minBottomPaneHeightDp: Int, bottomControlsHeightDp: Int) -> Bool {
    posture == .tabletop && !companionPane && lowerHeightDp >= minBottomPaneHeightDp + bottomControlsHeightDp
}