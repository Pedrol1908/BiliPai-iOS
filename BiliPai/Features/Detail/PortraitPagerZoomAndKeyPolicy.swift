import Foundation

/// 上游 video/ui/pager/PortraitPagerZoomAndKeyPolicy.kt 的 Swift 对照：竖屏分页缩放与按键策略（双击缩放 1..2.5、步进 0.25、重置、缩放指示与按键提示显隐）。
struct PortraitPagerZoomAndKeyPolicySpec: Equatable {
    var zoomScale: Float
    var canResetZoom: Bool
    var showsZoomIndicator: Bool
    var showsKeyHint: Bool
    var maxZoomScale: Float = 2.5
    var zoomStep: Float = 0.25
}

func resolvePortraitPagerZoomAndKeyPolicySpec(zoomScale: Float, keyHintActive: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> PortraitPagerZoomAndKeyPolicySpec {
    let scale = min(max(zoomScale, 1), 2.5)
    return PortraitPagerZoomAndKeyPolicySpec(zoomScale: scale, canResetZoom: scale > 1, showsZoomIndicator: scale > 1, showsKeyHint: keyHintActive && componentMotionEnabled && !reduceMotion)
}

func resolvePortraitPagerDaZoomScale(current: Float, doubleTapped: Bool) -> Float {
    let scale = min(max(current, 1), 2.5)
    if !doubleTapped { return scale }
    return scale >= 2.5 ? 1 : min(scale + 0.75, 2.5)
}