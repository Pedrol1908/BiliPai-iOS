import Foundation

/// 上游 video/ui/components/InputPanelMotion.kt 的 Swift 对照：输入面板动效状态（可见度 * (1-返回进度)、挂载/打开状态与关闭回调）。
struct InputPanelMotionState: Equatable {
    private(set) var visibility: Float = 0
    private(set) var backProgress: Float = 0
    private(set) var mounted: Bool = false
    private(set) var isOpen: Bool = false

    var visibleFraction: Float { visibility * (1 - backProgress) }

    mutating func beginOpen() {
        mounted = true
        if backProgress > 0 {
            visibility = visibleFraction
            backProgress = 0
        }
    }

    mutating func completeOpen() {
        visibility = 1; isOpen = true; mounted = true
    }

    mutating func completeClose() {
        visibility = 0; isOpen = false; mounted = false; backProgress = 0
    }

    mutating func updateBackProgress(_ progress: Float) { backProgress = min(max(progress, 0), 1) }

    mutating func setVisibility(_ value: Float) { visibility = min(max(value, 0), 1) }
}

func shouldMountInputPanelOnActivate(active: Bool, mounted: Bool) -> Bool {
    active || mounted
}

func shouldNotifyInputPanelClosed(active: Bool, mounted: Bool) -> Bool {
    !active && mounted
}