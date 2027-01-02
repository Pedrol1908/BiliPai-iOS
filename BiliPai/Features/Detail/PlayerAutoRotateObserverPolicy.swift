import Foundation

/// 上游 video/screen/PlayerAutoRotateObserver.kt 的 Swift 对照：播放器自动旋转观察（系统自动旋转开关、传感器角度、方向策略与全屏模式门控）。
struct PlayerAutoRotateObserverSpec: Equatable {
    var userRotationEnabled: Bool
    var sensorRotationEnabled: Bool
    var orientationPolicy: String
    var sensorDegrees: Float
    var shouldRotateToLandscape: Bool
    var debounceMs: Int64 = 400
}

func resolvePlayerAutoRotateObserverSpec(userRotationEnabled: Bool, orientationPolicy: String, sensorDegrees: Float, isFullscreen: Bool, isLandscape: Bool) -> PlayerAutoRotateObserverSpec {
    let policy = ["AUTO", "PORTRAIT", "LANDSCAPE"].contains(orientationPolicy) ? orientationPolicy : "AUTO"
    let allowSensor = userRotationEnabled && policy == "AUTO" && isFullscreen
    let wantLandscape = allowSensor && (sensorDegrees >= 60 && sensorDegrees <= 120 || sensorDegrees <= -60)
    return PlayerAutoRotateObserverSpec(userRotationEnabled: userRotationEnabled, sensorRotationEnabled: allowSensor, orientationPolicy: policy, sensorDegrees: sensorDegrees, shouldRotateToLandscape: wantLandscape && !isLandscape)
}

func shouldLockPlayerOrientationForPolicy(_ policy: String) -> Bool { policy == "PORTRAIT" || policy == "LANDSCAPE" }