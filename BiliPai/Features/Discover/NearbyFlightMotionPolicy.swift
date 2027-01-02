import Foundation

/// 上游 nearby/NearbyFlightMotion.kt 的 Swift 对照：附近接力飞行过渡（起终点矩形插值、飞行进度、背景模糊与玻璃圆角、SDK 31 门槛与完成回调）。
struct NearbyFlightRectSpec: Equatable { var x: Float; var y: Float; var width: Float; var height: Float }

struct NearbyFlightMotionSpec: Equatable {
    var progress: Float
    var frame: NearbyFlightRectSpec
    var blurRadiusDp: Float
    var cornerRadiusDp: Float = 24
    var completes: Bool
    var supportedBlur: Bool
}

func resolveNearbyFlightMotionSpec(progress: Float, from: NearbyFlightRectSpec, to: NearbyFlightRectSpec, sdkInt: Int) -> NearbyFlightMotionSpec {
    let p = min(max(progress, 0), 1)
    let frame = NearbyFlightRectSpec(x: from.x + (to.x - from.x) * p, y: from.y + (to.y - from.y) * p, width: from.width + (to.width - from.width) * p, height: from.height + (to.height - from.height) * p)
    let supported = sdkInt >= 31
    return NearbyFlightMotionSpec(progress: p, frame: frame, blurRadiusDp: supported ? 16 * (1 - p) : 0, completes: p >= 1, supportedBlur: supported)
}

func shouldCancelNearbyFlightMotion(interrupted: Bool) -> Bool { interrupted }