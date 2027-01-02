import Foundation

/// 上游 home/components/BottomBarLiveIcons.kt 的 Swift 对照：直播信号波纹底栏图标几何参数（24dp 网格、中心圆点 + 双层信号弧）。
struct BottomBarLiveIconGeometry: Equatable {
    var name: String
    var canvasDp: Int = 24
    var dotRadius: Float
    var strokeWidth: Float
    var innerArcRadius: Float = 5.2
    var innerArcDegrees: Float = 42
    var centerX: Float = 12
    var centerY: Float = 12
    var strokeCapRound: Bool = true
    var strokeJoinRound: Bool = true
}

func resolveBottomBarLiveIconGeometry(filled: Bool) -> BottomBarLiveIconGeometry {
    filled ? BottomBarLiveIconGeometry(name: "BottomBarLiveFilled", dotRadius: 2.65, strokeWidth: 2.35) : BottomBarLiveIconGeometry(name: "BottomBarLiveOutlined", dotRadius: 2.0, strokeWidth: 1.95)
}

func resolveBottomBarLiveIconInnerArcStartX(radius: Float = 5.2, angleDegrees: Float = 42, centerX: Float = 12) -> Float {
    centerX + radius * cos(angleDegrees * Float.pi / 180)
}