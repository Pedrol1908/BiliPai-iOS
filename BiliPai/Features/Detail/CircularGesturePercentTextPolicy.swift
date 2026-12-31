import Foundation

/// 上游 video/ui/components/CircularGesturePercentText.kt 的 Swift 对照：圆形手势百分比钳制/文本格式/显示取整与缓动参数。
let CIRCULAR_PERCENT_EASING_X1: Float = 0.16
let CIRCULAR_PERCENT_EASING_Y1: Float = 1.0
let CIRCULAR_PERCENT_EASING_X2: Float = 0.3
let CIRCULAR_PERCENT_EASING_Y2: Float = 1.0

func clampCircularGesturePercent(_ percent: Int) -> Int {
    min(max(percent, 0), 100)
}

func formatCircularGesturePercent(_ percent: Int) -> String {
    "\(clampCircularGesturePercent(percent))%"
}

func circularGestureDisplayedPercent(_ value: Float) -> Int {
    min(max(Int(value.rounded()), 0), 100)
}