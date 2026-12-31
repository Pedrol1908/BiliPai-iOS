import Foundation

/// 上游 GlassGestureLevelHapticPolicy.kt 的 Swift 对照：液态玻璃手势 20 格刻度/4 格大刻度触感与边界锁存。
enum GlassLevelFeedback: Equatable { case tick, major, boundary }

final class GlassGestureLevelHapticPolicy {
    static let tickRulerCount = 21
    static let tickRulerMajorInterval = 4
    private let lastTick = tickRulerCount - 1
    private var previous: Float?
    private var lastCrossedTick = -1
    private var lastPulseTick = -1
    private var lastPulseMillis: Int64?
    private var latchedLimit: Float?

    func update(progress: Float, nowMillis: Int64) -> GlassLevelFeedback? {
        let current = min(max(progress, 0), 1)
        let from = previous
        previous = current
        let atLimit = current == 0 || current == 1
        if from == nil { if atLimit { latchedLimit = current }; return nil }
        guard let from else { return nil }
        if from == current { return nil }
        if current >= 0.03 && current <= 0.97 { latchedLimit = nil }
        if atLimit {
            if latchedLimit == current { return nil }
            latchedLimit = current
            lastCrossedTick = current == 0 ? 0 : lastTick
            lastPulseTick = lastCrossedTick
            lastPulseMillis = nowMillis
            return .boundary
        }
        let up = current > from
        let position = current * Float(lastTick)
        let index = up ? Int(position) : Int(ceil(position))
        let mark = Float(index) / Float(lastTick)
        if index == lastCrossedTick || (up && mark <= from) || (!up && mark >= from) { return nil }
        lastCrossedTick = index
        let interval = Self.tickRulerMajorInterval
        let nearestMajor = up ? (index / interval * interval) : ((index + interval - 1) / interval * interval)
        let majorMark = Float(nearestMajor) / Float(lastTick)
        let major = up ? majorMark > from : majorMark < from
        let skipped = abs(index - lastPulseTick) > 1
        let minInterval: Int64 = (major || skipped) ? 44 : 64
        if let lastPulseMillis, nowMillis - lastPulseMillis < minInterval { return nil }
        lastPulseTick = index
        lastPulseMillis = nowMillis
        return major ? .major : .tick
    }
}