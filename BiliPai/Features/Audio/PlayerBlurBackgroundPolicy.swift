import Foundation

/// 上游 audio/lyrics/halcyon/PlayerBlurBackground.kt 的 Swift 对照：歌词动态背景（0.90 中性回退占比、通道差 32 严格中性、1/6 降采样模糊、4 个色斑中心轨道公式）。
let BEAUTIFUL_LYRICS_NEUTRAL_FALLBACK_SHARE: Float = 0.90
let BEAUTIFUL_LYRICS_NEUTRAL_MAX_CHANNEL_SPREAD = 32
let BEAUTIFUL_LYRICS_BLUR_DOWNSCALE: Float = 6

struct LyricBlobCenterSpec: Equatable { var x: Float; var y: Float }

func beautifulLyricsBlobCenters(progress: Float) -> [LyricBlobCenterSpec] {
    let p = min(max(progress, 0), 1)
    let t = Double(p) * Double.pi * 2.0
    func f(_ value: Double) -> Float { Float(value) }
    return [
        LyricBlobCenterSpec(x: f(0.12 + 0.42 * sin(t)), y: f(0.18 + 0.34 * cos(t))),
        LyricBlobCenterSpec(x: f(0.86 + 0.36 * cos(t * 2 + 0.35)), y: f(0.26 + 0.36 * sin(t + 0.8))),
        LyricBlobCenterSpec(x: f(0.44 + 0.46 * sin(t * 2 + 1.4)), y: f(0.58 + 0.32 * cos(t * 3 + 0.25))),
        LyricBlobCenterSpec(x: f(0.72 + 0.42 * cos(t + 2.1)), y: f(0.84 + 0.28 * sin(t * 2 + 1.1))),
    ]
}

func isBeautifulLyricsStrictNeutral(saturation: Float, channelSpread: Int) -> Bool {
    saturation < 0.18 && channelSpread <= BEAUTIFUL_LYRICS_NEUTRAL_MAX_CHANNEL_SPREAD
}

func resolveBeautifulLyricsNeutralFallbackShare(neutralPixels: Int, totalPixels: Int) -> Float {
    guard totalPixels > 0 else { return 0 }
    return Float(neutralPixels) / Float(totalPixels)
}