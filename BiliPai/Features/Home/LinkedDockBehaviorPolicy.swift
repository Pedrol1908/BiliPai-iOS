import Foundation

/// 上游 home/components/LinkedDockBehavior.kt 的 Swift 对照：听视频小横条与底栏联动滚动累计、播放存在态动画状态与槽位保留。
struct LinkedDockScrollState: Equatable {
    private(set) var previousOffset: Float = 0
    private(set) var accumulated: Float = 0

    mutating func reset(offset: Float) { previousOffset = offset; accumulated = 0 }

    /// 滚动中且启用时累计 delta；回调返回 true 表示消费并清零累计。
    mutating func consume(offset: Float, scrolling: Bool, enabled: Bool, onScroll: (Float, Float, Float) -> Bool) {
        let delta = offset - previousOffset
        previousOffset = offset
        if !scrolling || !enabled { accumulated = 0; return }
        accumulated += delta
        if onScroll(offset, delta, accumulated) { accumulated = 0 }
    }
}

struct LinkedDockPlaybackPresenceState: Equatable {
    var progress: Float = 0
    var entering: Bool = false
    var retainingSlot: Bool = false
    var hasContent: Bool = false

    mutating func update(hasAudio: Bool, animatePresence: Bool, reduceMotion: Bool) {
        let target: Float = hasAudio ? 1 : 0
        if !animatePresence || progress == target {
            entering = false; progress = target; retainingSlot = hasAudio; hasContent = hasAudio; return
        }
        if hasAudio {
            retainingSlot = true; hasContent = true
            if reduceMotion { entering = false; progress = 1 } else { entering = true; progress = 1 }
        } else {
            if reduceMotion { entering = false; progress = 0; retainingSlot = false; hasContent = false } else { entering = false }
        }
    }
}

func accumulateLinkedDockScroll(_ accumulated: Float, delta: Float, threshold: Float = 0) -> Float {
    if abs(delta) <= threshold { return accumulated }
    return accumulated + delta
}