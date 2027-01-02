import Foundation

/// 上游 live/components/LiveLandscapeInteractionWindow.kt 的 Swift 对照：横屏直播互动窗口（展开/收起、拖动位置钳制、全屏切换、设置与关闭入口、锚点弹层）。
struct LiveLandscapeInteractionWindowSpec: Equatable {
    var visible: Bool
    var expanded: Bool
    var offsetX: Float
    var offsetY: Float
    var canToggleFullscreen: Bool
    var canOpenSettings: Bool
    var canClose: Bool = true
    var glassMenuAttached: Bool = true
}

func resolveLiveLandscapeInteractionWindowSpec(visible: Bool, expanded: Bool, offsetX: Float, offsetY: Float, boundsWidth: Float, boundsHeight: Float, windowWidth: Float, windowHeight: Float, fullscreenAvailable: Bool) -> LiveLandscapeInteractionWindowSpec {
    let maxX = max(boundsWidth - windowWidth, 0)
    let maxY = max(boundsHeight - windowHeight, 0)
    return LiveLandscapeInteractionWindowSpec(visible: visible, expanded: expanded, offsetX: min(max(offsetX, 0), maxX), offsetY: min(max(offsetY, 0), maxY), canToggleFullscreen: fullscreenAvailable, canOpenSettings: visible)
}

func resolveLiveInteractionWindowToggleExpanded(_ expanded: Bool) -> Bool { !expanded }