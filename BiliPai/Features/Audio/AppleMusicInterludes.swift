import Foundation

/// 上游 halcyon/AppleMusicInterludes.kt 的 Swift 对照：Apple Music 间奏三点动画组状态/逐点淡出/时间线索引与间奏区间生成。
private let INTERLUDE_MIN_GAP_MS: Int64 = 7_000
private let INTERLUDE_DOT_COUNT = 3
private let INTERLUDE_BREATH_MS: Int64 = 4_000
private let INTERLUDE_EXIT_SWELL_MS: Int64 = 750
private let INTERLUDE_EXIT_SHRINK_MS: Int64 = 250
private let INTERLUDE_DOT_FINAL_FADE_MS: Int64 = 750

struct AppleMusicInterludeGroupState: Equatable {
    let scale: Float
    let alpha: Float
}

struct AppleMusicInterlude: Equatable, Hashable {
    let startMs: Int64
    let endMs: Int64
    let nextLineIndex: Int
    func isActiveAt(_ positionMs: Int64) -> Bool { positionMs >= startMs && positionMs < endMs }
}

func resolveAppleMusicInterludeGroupState(interlude: AppleMusicInterlude, positionMs: Int64) -> AppleMusicInterludeGroupState {
    let remainingMs = max(interlude.endMs - positionMs, 0)
    let elapsedMs = max(positionMs - interlude.startMs, 0)
    let totalExitMs = INTERLUDE_EXIT_SWELL_MS + INTERLUDE_EXIT_SHRINK_MS
    if remainingMs <= INTERLUDE_EXIT_SHRINK_MS {
        let fraction = Float(remainingMs) / Float(INTERLUDE_EXIT_SHRINK_MS)
        return AppleMusicInterludeGroupState(scale: 0.5 + 0.7 * fraction, alpha: fraction)
    }
    if remainingMs <= totalExitMs {
        let fraction = Float(totalExitMs - remainingMs) / Float(INTERLUDE_EXIT_SWELL_MS)
        return AppleMusicInterludeGroupState(scale: 1 + 0.2 * min(max(fraction, 0), 1), alpha: 1)
    }
    let phase = Float(elapsedMs % INTERLUDE_BREATH_MS) / Float(INTERLUDE_BREATH_MS) * 2 * Float.pi
    return AppleMusicInterludeGroupState(scale: 1.1 - 0.1 * cos(phase), alpha: 1)
}

func resolveAppleMusicInterludeDotAlpha(interlude: AppleMusicInterlude, positionMs: Int64, dotIndex: Int) -> Float {
    let durationMs = Float(max(interlude.endMs - interlude.startMs, 1))
    let segmentMs = (durationMs + Float(INTERLUDE_DOT_FINAL_FADE_MS)) / Float(INTERLUDE_DOT_COUNT)
    let safeIndex = min(max(dotIndex, 0), INTERLUDE_DOT_COUNT - 1)
    let startMs = Float(safeIndex) * segmentMs
    let endMs = safeIndex == INTERLUDE_DOT_COUNT - 1 ? durationMs : Float(safeIndex + 1) * segmentMs
    let elapsedMs = Float(max(positionMs - interlude.startMs, 0))
    if elapsedMs <= startMs { return 1 }
    if elapsedMs >= endMs { return 0 }
    return 1 - (elapsedMs - startMs) / max(endMs - startMs, 1)
}

func resolveAppleMusicInterludeDotTimelineIndex(visualIndex: Int) -> Int {
    INTERLUDE_DOT_COUNT - 1 - min(max(visualIndex, 0), INTERLUDE_DOT_COUNT - 1)
}

extension Array where Element == HalcyonLyricLine {
    func interludes() -> [AppleMusicInterlude] {
        if isEmpty { return [] }
        var result: [AppleMusicInterlude] = []
        if let first = first, first.timeMs >= INTERLUDE_MIN_GAP_MS {
            result.append(AppleMusicInterlude(startMs: 0, endMs: first.timeMs, nextLineIndex: 0))
        }
        if count > 1 {
            for index in 1..<count {
                let previous = self[index - 1]
                let next = self[index]
                let gapStart = previous.primaryEndMs(nextLine: next)
                if next.timeMs - gapStart >= INTERLUDE_MIN_GAP_MS {
                    result.append(AppleMusicInterlude(startMs: gapStart, endMs: next.timeMs, nextLineIndex: index))
                }
            }
        }
        return result
    }
}