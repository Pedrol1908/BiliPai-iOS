import Foundation

/// 上游 home/components/LastPositionPill.kt 的 Swift 对照：上次观看位置悬浮药丸（拖动存位置、贴边吸附、关闭隐藏、显示与淡入缩放、位置跨重组保存）。
struct LastPositionPillSpec: Equatable {
    var visible: Bool
    var xFraction: Float
    var yFraction: Float
    var snappedToEdge: Bool
    var dismissible: Bool = true
    var animatesAppear: Bool
    var persistsOffset: Bool = true
    var minTouchSizeDp: Float = 44
}

func resolveLastPositionPillSpec(hasHistory: Bool, positionXFraction: Float, positionYFraction: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> LastPositionPillSpec {
    let x = min(max(positionXFraction, 0), 1)
    let y = min(max(positionYFraction, 0), 1)
    let snapped = x <= 0.02 || x >= 0.98
    return LastPositionPillSpec(visible: hasHistory, xFraction: snapped ? (x <= 0.02 ? 0 : 1) : x, yFraction: y, snappedToEdge: snapped, animatesAppear: componentMotionEnabled && !reduceMotion)
}

func shouldDismissLastPositionPillOnClose() -> Bool { true }
func resolveLastPositionPillSnapX(_ fraction: Float) -> Float { min(max(fraction, 0), 1) < 0.5 ? 0 : 1 }