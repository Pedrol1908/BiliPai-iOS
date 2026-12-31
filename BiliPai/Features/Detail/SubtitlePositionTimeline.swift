import Foundation

/// 上游 SubtitlePositionTimeline.kt 的 Swift 对照：正偏移延后显示；endHoldMs 句尾空窗保留且结束毫秒仍属于当前句。
struct PlaybackPositionTimeline: Equatable {
    let positions: [Int64]
    init(_ positions: [Int64]) { self.positions = positions }
}

func subtitlePositionTimeline(primary: [SubtitleCue], secondary: [SubtitleCue] = [], offsetMs: Int64 = 0, endHoldMs: Int64 = 0) -> PlaybackPositionTimeline {
    var positions: [Int64] = []
    for cue in primary + secondary {
        positions.append(cue.startMs + offsetMs)
        positions.append(cue.endMs + offsetMs + endHoldMs + 1)
    }
    return PlaybackPositionTimeline(positions)
}