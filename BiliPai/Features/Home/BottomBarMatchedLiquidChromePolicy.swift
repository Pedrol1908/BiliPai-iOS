import Foundation

/// 上游 home/components/BottomBarMatchedLiquidChrome.kt 的 Swift 对照：底栏匹配液态玻璃（横向/纵向朝向、TOP/BOTTOM 捕获边与 BILIPAI_TUNED 渲染配置默认值）。
enum BottomBarLiquidOrientationSpec: String, Equatable { case horizontal = "HORIZONTAL", vertical = "VERTICAL" }
enum BottomBarMatchedDockEdgeSpec: String, Equatable { case top = "TOP", bottom = "BOTTOM" }

struct LiquidGlassRenderConfigSpec: Equatable {
    var tuningProgress: Float = 0.5
    var preset: String = "BILIPAI_TUNED"
    var navigationIconCrossScaleEnabled: Bool = true
}

func resolveBottomBarLiquidOrientationSpec(containerWidthDp: Float, containerHeightDp: Float) -> BottomBarLiquidOrientationSpec {
    containerHeightDp > containerWidthDp ? .vertical : .horizontal
}

func resolveBottomBarMatchedDockEdgeSpec(isTopDock: Bool) -> BottomBarMatchedDockEdgeSpec { isTopDock ? .top : .bottom }

func resolveBottomBarMatchedCaptureOverflowInsetsDp(insetDp: Float) -> (horizontal: Float, vertical: Float) {
    (horizontal: max(insetDp, 0), vertical: max(insetDp, 0))
}