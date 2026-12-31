import Foundation

/// 上游 TabletVideoInfoEntrancePolicy.kt 的 Swift 对照：平板视频信息入场动效规格。
enum TabletMotionTier: Equatable { case enhanced, normal, reduced }
struct TabletVideoInfoEntranceSpec: Equatable {
    let enabled: Bool
    let durationMillis: Int
    let staggerDelayMillis: Int
    let initialOffsetDivisor: Int
}

enum TabletVideoInfoEntrancePolicy {
    static func resolveTabletVideoInfoEntranceSpec(motionTier: TabletMotionTier, systemReduceMotion: Bool) -> TabletVideoInfoEntranceSpec {
        if systemReduceMotion || motionTier == .reduced {
            return TabletVideoInfoEntranceSpec(enabled: false, durationMillis: 0, staggerDelayMillis: 0, initialOffsetDivisor: 1)
        }
        if motionTier == .enhanced {
            return TabletVideoInfoEntranceSpec(enabled: true, durationMillis: 320, staggerDelayMillis: 60, initialOffsetDivisor: 10)
        }
        return TabletVideoInfoEntranceSpec(enabled: true, durationMillis: 260, staggerDelayMillis: 48, initialOffsetDivisor: 12)
    }
}