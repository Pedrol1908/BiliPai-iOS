import Foundation

/// 上游 video/ui/overlay/AspectRatioPanel.kt 的 Swift 对照：画面比例选择面板（左侧滑入、比例选项选中、纵向拖动收起、背景遮罩与淡入淡出）。
struct AspectRatioPanelSpec: Equatable {
    var visible: Bool
    var options: [String]
    var selectedIndex: Int
    var dragOffsetPx: Float
    var dragDismissThresholdPx: Float = 120
    var slidesFromLeft: Bool = true
    var dimsBackground: Bool = true
}

func resolveAspectRatioPanelSpec(visible: Bool, options: [String], selectedRatio: String, dragOffsetPx: Float) -> AspectRatioPanelSpec {
    let index = options.firstIndex(of: selectedRatio) ?? 0
    return AspectRatioPanelSpec(visible: visible, options: options, selectedIndex: max(index, 0), dragOffsetPx: max(dragOffsetPx, 0))
}

func shouldDismissAspectRatioPanelOnDrag(dragOffsetPx: Float, velocityY: Float, thresholdPx: Float = 120) -> Bool {
    dragOffsetPx >= thresholdPx || velocityY >= 800
}

func shouldDismissAspectRatioPanelOnSelect() -> Bool { true }