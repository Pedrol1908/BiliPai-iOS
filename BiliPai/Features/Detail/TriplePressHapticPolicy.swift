import Foundation

/// 上游 TriplePressHapticPolicy.kt 的 Swift 对照：三连蓄力进度节点、单调触感节奏追踪、强度倍率与富触感回调分发。
let TRIPLE_PRESS_CHARGE_CHECKPOINTS: [Float] = [0.16, 0.34, 0.51, 0.67, 0.81, 0.91]
let TRIPLE_PRESS_COMPLETE_SECOND_PULSE_DELAY_MS: Int64 = 65

enum TriplePressHapticCue: Equatable { case chargeTick, complete }
enum TriplePressRichHapticPattern: Equatable { case tripleChargeLow, tripleChargeMid, tripleChargeHigh, tripleComplete }

final class TriplePressHapticCadenceTracker {
    private let checkpoints: [Float]
    private var lastTriggeredIndex = -1
    private var completed = false

    init(checkpoints: [Float] = TRIPLE_PRESS_CHARGE_CHECKPOINTS) { self.checkpoints = checkpoints }

    func reset() {
        lastTriggeredIndex = -1
        completed = false
    }

    func onProgress(_ progress: Float) -> TriplePressHapticCue? {
        if completed { return nil }
        let clamped = min(max(progress, 0), 1)
        if clamped >= 1 {
            completed = true
            lastTriggeredIndex = checkpoints.count - 1
            return .complete
        }
        var highestCrossed = -1
        for (index, checkpoint) in checkpoints.enumerated() {
            if clamped >= checkpoint { highestCrossed = index } else { break }
        }
        if highestCrossed > lastTriggeredIndex {
            lastTriggeredIndex = highestCrossed
            return .chargeTick
        }
        return nil
    }
}

func resolveTripleChargeRichPattern(_ progress: Float) -> TriplePressRichHapticPattern {
    if progress < 0.45 { return .tripleChargeLow }
    if progress < 0.75 { return .tripleChargeMid }
    return .tripleChargeHigh
}

func resolveTripleChargeIntensityMultiplier(_ progress: Float) -> Float {
    let clamped = progress.isFinite ? min(max(progress, 0), 1) : 0
    return 0.66 + 0.34 * clamped
}

func performTriplePressRichHapticCue(richHaptics: (TriplePressRichHapticPattern) -> Void, cue: TriplePressHapticCue, progress: Float) {
    switch cue {
    case .chargeTick: richHaptics(resolveTripleChargeRichPattern(progress))
    case .complete: richHaptics(.tripleComplete)
    }
}

func performTriplePressScaledRichHapticCue(richHaptics: (TriplePressRichHapticPattern, Float) -> Void, cue: TriplePressHapticCue, progress: Float) {
    switch cue {
    case .chargeTick: richHaptics(resolveTripleChargeRichPattern(progress), resolveTripleChargeIntensityMultiplier(progress))
    case .complete: richHaptics(.tripleComplete, 1)
    }
}