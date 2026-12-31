import Foundation

/// 上游 AmbientEnvironment.kt 的 Swift 对照：环境光节能/严重状态判定（省电/低电量/热状态阈值）。
struct AmbientEnvironment: Equatable {
    var saving: Bool = false
    var severe: Bool = false
}

func isLowBatteryForAmbient(level: Int, scale: Int) -> Bool {
    level >= 0 && scale > 0 && level * 100 / scale <= 15
}

func resolveAmbientEnvironment(powerSaveMode: Bool, lowBattery: Bool, thermalStatus: Int) -> AmbientEnvironment {
    AmbientEnvironment(saving: powerSaveMode || lowBattery || thermalStatus >= 2, severe: thermalStatus >= 3)
}