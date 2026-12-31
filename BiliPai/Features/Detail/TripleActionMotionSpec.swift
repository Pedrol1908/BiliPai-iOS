import Foundation

/// 上游 TripleActionMotionSpec.kt 的 Swift 对照：三连庆祝动效规格与位置。
struct TripleActionMotionSpec: Equatable {
    let activationDurationMillis: Int
    let convergenceDurationMillis: Int
    let resolutionDurationMillis: Int
    let dwellDurationMillis: Int
    let usesConvergence: Bool
}

enum TripleCelebrationPlacement: Equatable { case centerOverlay, bottomTrailing }

enum TripleActionMotionPolicy {
    static func resolveTripleActionMotionSpec(reducedMotion: Bool) -> TripleActionMotionSpec {
        if reducedMotion {
            return TripleActionMotionSpec(activationDurationMillis: 120, convergenceDurationMillis: 0, resolutionDurationMillis: 180, dwellDurationMillis: 1200, usesConvergence: false)
        }
        return TripleActionMotionSpec(activationDurationMillis: 180, convergenceDurationMillis: 280, resolutionDurationMillis: 220, dwellDurationMillis: 1400, usesConvergence: true)
    }

    static func resolveTripleCelebrationPlacement(isFullscreen: Bool, isLandscape: Bool) -> TripleCelebrationPlacement { .bottomTrailing }
}