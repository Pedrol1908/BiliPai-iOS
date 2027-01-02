import Foundation

/// 上游 home/components/TopTabStylePolicy.kt 的 Swift 对照：首页顶部标签材质与指示器（PLAIN/BLUR/LIQUID_GLASS、重复点击滚到顶、紧凑指示器 30dp/9dp 与 6 项圆角/宽度调参）。
enum TopTabMaterialModeSpec: String, Equatable { case plain = "PLAIN", blur = "BLUR", liquidGlass = "LIQUID_GLASS" }
enum TopTabClickActionSpec: String, Equatable { case selectTab = "SELECT_TAB", scrollToTop = "SCROLL_TO_TOP" }
let COMPACT_TOP_TAB_INDICATOR_HEIGHT_DP: Float = 30
let COMPACT_TOP_TAB_INDICATOR_CORNER_DP: Float = 9

func resolveHomeTopTabMaterialModeSpec(headerBlurEnabled: Bool) -> TopTabMaterialModeSpec {
    headerBlurEnabled ? .blur : .plain
}

func resolveTopTabClickActionSpec(index: Int, selectedIndex: Int) -> TopTabClickActionSpec {
    index == selectedIndex ? .scrollToTop : .selectTab
}

func resolveTopTabRenderMaterialModeSpec(liquidGlassEnabled: Bool, hasHazeState: Bool) -> TopTabMaterialModeSpec {
    if liquidGlassEnabled { return .liquidGlass }
    if hasHazeState { return .blur }
    return .plain
}

struct TopTabVisualTuningSpec: Equatable {
    var nonFloatingIndicatorHeightDp: Float = 30
    var nonFloatingIndicatorCornerDp: Float = 9
    var nonFloatingIndicatorWidthRatio: Float = 0.72
    var nonFloatingIndicatorMinWidthDp: Float = 52
    var nonFloatingIndicatorHorizontalInsetDp: Float = 18
    var floatingIndicatorWidthMultiplier: Float = 1.18
    var floatingIndicatorMinWidthDp: Float = 88
    var floatingIndicatorMaxWidthDp: Float = 120
    var floatingIndicatorMaxWidthToItemRatio: Float = 1.18
    var floatingIndicatorHeightDp: Float = 30
    var tabTextSizeSp: Float = 15
    var tabTextLineHeightSp: Float = 20
    var tabContentMinHeightDp: Float = 30
    var tabIconWithTextSizeDp: Float = 18
    var tabIconOnlySizeDp: Float = 18
    var tabIconTextSpacingDp: Float = 6
}

func resolveTopTabVisualTuningSpec(presentation: String) -> TopTabVisualTuningSpec {
    if presentation == "MOVING_CAPSULE" {
        return TopTabVisualTuningSpec(nonFloatingIndicatorWidthRatio: 1.18, nonFloatingIndicatorMinWidthDp: 84, nonFloatingIndicatorHorizontalInsetDp: 0)
    }
    return TopTabVisualTuningSpec()
}

func resolveHomeTopEdgeButtonCornerRadiusSpec(buttonSizeDp: Float) -> Float { min(max(buttonSizeDp * 0.5, 0), buttonSizeDp) }