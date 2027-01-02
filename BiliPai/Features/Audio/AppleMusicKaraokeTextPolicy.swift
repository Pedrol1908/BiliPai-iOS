import Foundation

/// 上游 audio/lyrics/halcyon/AppleMusicKaraokeText.kt 的 Swift 对照：逐字卡拉 OK 文本（软边 2.5 字×0.5em=1.25em、暗部 0.36/0.35、羽化 0.15 与全尾迹 0.12..0.72 钳制、七色彩虹 7 色与 HDR 1.5 倍）。
let QZ_KARAOKE_SOFT_EDGE_CHARS: Float = 2.5
let QZ_KARAOKE_LATIN_ADVANCE_EM: Float = 0.5
let QZ_KARAOKE_SOFT_EDGE_EM: Float = 2.5 * 0.5
let QZ_KARAOKE_DIM_ALPHA_FACTOR: Float = 0.35
let DEFAULT_KARAOKE_DIM_ALPHA_FACTOR: Float = 0.36
let DEFAULT_KARAOKE_FEATHER: Float = 0.15
let LYRIC_HDR_BRIGHTNESS_RATIO: Float = 1.5
let LYRIC_SPECTRUM_RAINBOW_HEX: [UInt32] = [0xFFFF3B30, 0xFFFF9500, 0xFFFFCC00, 0xFF34C759, 0xFF5AC8FA, 0xFF007AFF, 0xFFAF52DE]

func karaokeTrailFeatherSpec(fullTrailBreath: Bool, wordWidthPx: Float, fontSizePx: Float = 0) -> Float {
    if !fullTrailBreath { return DEFAULT_KARAOKE_FEATHER }
    let size = fontSizePx > 0 ? fontSizePx : 40
    let softPx = size * QZ_KARAOKE_SOFT_EDGE_EM
    return min(max(softPx / max(wordWidthPx, 1), 0.12), 0.72)
}

func karaokeRainbowHueDegreesSpec(position: Float) -> Float {
    min(max(position, 0), 1) * 300
}

func isInlineRubyPronunciationSpec(text: String) -> Bool {
    text.contains("（") || text.contains("(") || text.contains("｛")
}