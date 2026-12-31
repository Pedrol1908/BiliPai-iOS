import Foundation

/// 上游 PlaybackTransitionPolicy.kt 的 Swift 对照：切画质过渡期间的位置/画质保持策略。
enum PlaybackTransitionPolicy {
    static let positionToleranceMs: Int64 = 500

    static func shouldHoldPlaybackTransitionPosition(playerPositionMs: Int64, transitionPositionMs: Int64?, toleranceMs: Int64 = positionToleranceMs) -> Bool {
        guard let transitionPositionMs else { return false }
        return abs(playerPositionMs - transitionPositionMs) > toleranceMs
    }

    static func shouldHoldPlaybackResumeTransitionPosition(playerPositionMs: Int64, transitionPositionMs: Int64?, toleranceMs: Int64 = positionToleranceMs) -> Bool {
        guard let transitionPositionMs else { return false }
        return playerPositionMs < transitionPositionMs - toleranceMs
    }

    static func resolveDisplayedPlaybackTransitionPosition(playerPositionMs: Int64, transitionPositionMs: Int64?) -> Int64 {
        if shouldHoldPlaybackTransitionPosition(playerPositionMs: playerPositionMs, transitionPositionMs: transitionPositionMs) {
            return transitionPositionMs ?? playerPositionMs
        }
        return playerPositionMs
    }

    static func resolveDisplayedQualityId(currentQuality: Int, requestedQuality: Int?, isQualitySwitching: Bool) -> Int {
        isQualitySwitching ? (requestedQuality ?? currentQuality) : currentQuality
    }
}