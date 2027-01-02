import Foundation

/// 上游 audio/lyrics/halcyon/AppleMusicLyricLine.kt 的 Swift 对照：Apple Music 歌词行（副行间距 5dp、状态栏副行 120f 时长/110ms 动画、对唱歌词 v2 右对齐/v1 左对齐与背景词时间窗）。
let APPLE_MUSIC_LYRIC_SECONDARY_ROW_SPACING_DP: Float = 5
let STATUS_BAR_SECONDARY_LIFT_DURATION_MS: Float = 120
let STATUS_BAR_SECONDARY_LIFT_ANIMATION_MS: Int = 110

func resolveAppleMusicLyricDuetTextAlign(agent: String, defaultAlign: String) -> String {
    let lower = agent.lowercased()
    if lower == "v2" { return "END" }
    if lower == "v1" { return "START" }
    return defaultAlign
}

func isAppleMusicBackgroundLineActiveAt(positionMs: Int64, backgroundStartMs: Int64?, backgroundEndMs: Int64?, lineEndMs: Int64?) -> Bool {
    guard let start = backgroundStartMs else { return false }
    guard let end = backgroundEndMs ?? lineEndMs else { return false }
    let safeEnd = max(end, start + 1)
    return positionMs >= start && positionMs < safeEnd
}

func resolveAppleMusicStackedSecondaryPaddingDp(aboveOriginal: Bool) -> Float {
    aboveOriginal ? -APPLE_MUSIC_LYRIC_SECONDARY_ROW_SPACING_DP : APPLE_MUSIC_LYRIC_SECONDARY_ROW_SPACING_DP
}