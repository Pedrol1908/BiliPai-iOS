import Foundation

/// 上游 Md3GestureLevelHapticPolicy.kt 的 Swift 对照：手势百分比档位/边界触感反馈（70ms 冷却、5% 步进）。
enum GestureLevelHapticFeedback: Equatable { case tick, boundary }

final class Md3GestureLevelHapticPolicy {
    private var previousPercent: Int?
    private var lastFeedbackPercent: Int?
    private var lastFeedbackTimeMillis: Int64?
    private var latchedBoundary: Int?

    func update(percent: Int, active: Bool, nowMillis: Int64) -> GestureLevelHapticFeedback? {
        if !active {
            previousPercent = nil; lastFeedbackPercent = nil; lastFeedbackTimeMillis = nil; latchedBoundary = nil
            return nil
        }
        let current = min(max(percent, 0), 100)
        let previous = previousPercent
        previousPercent = current
        if previous == nil {
            latchedBoundary = (current == 0 || current == 100) ? current : nil
            return nil
        }
        if let latched = latchedBoundary, abs(current - latched) >= 3 { latchedBoundary = nil }
        if current == previous { return nil }
        let feedback: GestureLevelHapticFeedback
        if current == 0 || current == 100 {
            if latchedBoundary == current { return nil }
            latchedBoundary = current
            feedback = .boundary
        } else {
            guard let previous, abs(current - previous) >= 5 else { return nil }
            if let last = lastFeedbackPercent, abs(current - last) < 5 { return nil }
            if let lastTime = lastFeedbackTimeMillis, nowMillis - lastTime < 70 { return nil }
            feedback = .tick
        }
        lastFeedbackPercent = current
        lastFeedbackTimeMillis = nowMillis
        return feedback
    }
}