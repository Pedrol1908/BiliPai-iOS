import Foundation

/// 上游 SpecialDanmakuThermalPolicy.kt 的 Swift 对照：高级弹幕按设备热控等级限制最小帧间隔。
enum DeviceThermalTier: Equatable { case normal, elevated, critical }

enum SpecialDanmakuThermalPolicy {
    static let interval60HzNs: Int64 = 14_583_333
    static let interval30HzNs: Int64 = 29_166_667
    static let heavySceneThreshold = 12

    static func resolveMinFrameIntervalNs(thermalTier: DeviceThermalTier, activeCount: Int) -> Int64 {
        switch thermalTier {
        case .normal: return 0
        case .elevated: return activeCount > heavySceneThreshold ? interval30HzNs : interval60HzNs
        case .critical: return interval30HzNs
        }
    }
}