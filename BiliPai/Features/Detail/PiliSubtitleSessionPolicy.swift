import Foundation

/// 上游 video/subtitle/PiliSubtitleSession.kt 的 Swift 对照：Pili 字幕会话（按播放位置取当前字幕、双语/仅中文/仅外语/关闭模式、字号缩放、描边阴影与底部偏移）。
struct PiliSubtitleCueSpec: Equatable {
    var startMs: Int64
    var endMs: Int64
    var primaryText: String
    var secondaryText: String?
}

struct PiliSubtitleSessionSpec: Equatable {
    var visible: Bool
    var primaryText: String?
    var secondaryText: String?
    var fontSizeScale: Float
    var bottomOffsetDp: Float
    var usesStroke: Bool
    var displayMode: String
}

func resolvePiliSubtitleCue(cues: [PiliSubtitleCueSpec], positionMs: Int64) -> PiliSubtitleCueSpec? {
    cues.first { positionMs >= $0.startMs && positionMs < $0.endMs }
}

func resolvePiliSubtitleSessionSpec(cues: [PiliSubtitleCueSpec], positionMs: Int64, displayMode: String, fontSizeScale: Float, bottomOffsetDp: Float, hasBilingualTrack: Bool) -> PiliSubtitleSessionSpec {
    let cue = resolvePiliSubtitleCue(cues: cues, positionMs: positionMs)
    let primary: String?
    let secondary: String?
    switch displayMode {
    case "OFF": primary = nil; secondary = nil
    case "PRIMARY_ONLY": primary = cue?.primaryText; secondary = nil
    case "SECONDARY_ONLY": primary = cue?.secondaryText; secondary = nil
    default:
        primary = cue?.primaryText
        secondary = hasBilingualTrack ? cue?.secondaryText : nil
    }
    return PiliSubtitleSessionSpec(visible: primary != nil, primaryText: primary, secondaryText: secondary, fontSizeScale: min(max(fontSizeScale, 0.6), 2), bottomOffsetDp: max(bottomOffsetDp, 0), usesStroke: true, displayMode: displayMode)
}