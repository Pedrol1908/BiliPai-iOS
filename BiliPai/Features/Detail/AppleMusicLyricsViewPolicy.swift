import Foundation

/// 上游 audio/lyrics/halcyon/AppleMusicLyricsView.kt 的 Swift 对照：Apple Music 歌词视图（双击禁用、开头元数据 frac 跳转、首尾内边距与焦点偏移公式、间奏行号映射、平滑歌词推进与手动滚动/弹簧常量）。
let MANUAL_SCROLL_BLUR_RESUME_DELAY_MS: Int64 = 3_000
let MANUAL_SCROLL_RECENTER_DELAY_MS: Int64 = 2_000
let CONE_SCROLL_DAMPING_RATIO: Float = 1.25
let CONE_SCROLL_STIFFNESS: Float = 200
let CONE_SCROLL_VISIBILITY_THRESHOLD_PX: Float = 0.75
let CONE_SCROLL_CORRECTION_PASSES = 2
let LYRIC_LINE_DEFAULT_DURATION_MS: Int64 = 4_000

func lyricLineDoubleTapEnabledSpec(wordSeekEnabled: Bool) -> Bool { !wordSeekEnabled }

func resolveOpeningLyricSeekPositionSpec(lineStartMs: Int64, lineEndMs: Int64?, isOpeningMetadata: Bool, fraction: Float) -> Int64? {
    guard let end = lineEndMs, isOpeningMetadata, end > lineStartMs else { return nil }
    return lineStartMs + Int64(Double(end - lineStartMs) * Double(min(max(fraction, 0), 1)))
}

func resolveAppleMusicLyricsLeadingPaddingSpec(viewportHeightDp: Float, focusOffsetRatio: Float, minimumTopPaddingDp: Float, focusOffsetNudgeDp: Float = 0, fixedFocusOffsetDp: Float? = nil) -> Float {
    let offset = fixedFocusOffsetDp ?? (viewportHeightDp * min(max(focusOffsetRatio, 0), 1))
    return max(minimumTopPaddingDp, max(offset - focusOffsetNudgeDp, 0))
}

func resolveAppleMusicLyricsTrailingPaddingSpec(viewportHeightDp: Float, focusOffsetRatio: Float, trailingLineHeightDp: Float, minimumBottomPaddingDp: Float, focusOffsetNudgeDp: Float = 0, fixedFocusOffsetDp: Float? = nil) -> Float {
    let offset = fixedFocusOffsetDp ?? (viewportHeightDp * min(max(focusOffsetRatio, 0), 1))
    let required = max(viewportHeightDp - offset + focusOffsetNudgeDp - trailingLineHeightDp, 0)
    return max(minimumBottomPaddingDp, required)
}

func resolveAppleMusicLyricsFocusOffsetSpec(viewportHeightPx: Int, focusOffsetRatio: Float, itemHeightPx: Int) -> Int {
    let preferred = Int((Float(viewportHeightPx) * min(max(focusOffsetRatio, 0), 1)).rounded())
    let maximum = max(viewportHeightPx - itemHeightPx, 0)
    return min(max(preferred, 0), maximum)
}

func resolveAppleMusicLyricsScrollTargetIndexSpec(activeLyricIndex: Int, activeInterludeNextLineIndex: Int?, interludeNextLineIndexes: [Int], backgroundFocusLineIndex: Int? = nil) -> Int {
    let interludes = interludeNextLineIndexes
    if let next = activeInterludeNextLineIndex {
        return next + interludes.filter { $0 < next }.count
    }
    let source = backgroundFocusLineIndex ?? activeLyricIndex
    return source + interludes.filter { $0 <= source }.count
}

func resolveAppleMusicLyricsBackgroundFocusIndexSpec(activeLyricIndex: Int, lyricCount: Int, hasBackground: Bool) -> Int? { nil }

func isAppleMusicLineActiveAtSpec(positionMs: Int64, lineStartMs: Int64, lineEndMs: Int64?) -> Bool {
    let end = lineEndMs ?? (lineStartMs + LYRIC_LINE_DEFAULT_DURATION_MS)
    return positionMs >= lineStartMs && positionMs < max(end, lineStartMs + 1)
}

func nextSmoothLyricPositionMsSpec(displayMs: Int64, sampledMs: Int64, frameDeltaMs: Int64, playing: Bool, playbackSpeed: Float = 1, seekThresholdMs: Int64 = 1_500, backwardToleranceMs: Int64 = 80) -> Int64 {
    if !playing { return sampledMs }
    if frameDeltaMs > seekThresholdMs { return sampledMs }
    let speed: Float = (playbackSpeed.isFinite && playbackSpeed > 0) ? playbackSpeed : 1
    let predicted = displayMs + Int64((Double(max(frameDeltaMs, 0)) * Double(speed)).rounded())
    let delta = sampledMs - predicted
    if abs(delta) > seekThresholdMs { return sampledMs }
    if delta < -backwardToleranceMs { return sampledMs }
    if delta < 0 && -delta <= backwardToleranceMs { return predicted }
    if delta > 80 { return predicted + delta / 4 }
    return predicted
}