import Foundation

/// 上游 video/ui/components/LandscapeSidePanel.kt 的 Swift 对照：横屏侧边面板（面板宽度、展开/收起偏移、拖动进度、松手吸附与内容裁切）。
struct LandscapeSidePanelSpec: Equatable {
    var panelWidthDp: Float
    var offsetDp: Float
    var openFraction: Float
    var isOpen: Bool
    var snapsToOpenOrClosed: Bool
    var clipsContent: Bool = true
}

func resolveLandscapeSidePanelSpec(panelWidthDp: Float, dragOffsetDp: Float, opened: Bool, animates: Bool) -> LandscapeSidePanelSpec {
    let width = max(panelWidthDp, 1)
    let offset = min(max(dragOffsetDp, 0), width)
    let fraction = 1 - offset / width
    return LandscapeSidePanelSpec(panelWidthDp: width, offsetDp: offset, openFraction: fraction, isOpen: fraction >= 0.5, snapsToOpenOrClosed: animates)
}

func resolveLandscapeSidePanelSettleOffset(panelWidthDp: Float, openFraction: Float) -> Float {
    openFraction >= 0.5 ? 0 : max(panelWidthDp, 1)
}