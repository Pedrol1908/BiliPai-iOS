import Foundation

/// 上游 DanmakuAdaptiveContrastPolicy.kt 的 Swift 对照：弹幕自动对比度调色板、像素亮度采样与亮/暗背景迟滞判定。
let DANMAKU_TEXT_COLOR_AUTO_CONTRAST = 1
let DANMAKU_ADAPTIVE_DARK_TEXT_COLOR: UInt32 = 0xFF141414
let DANMAKU_ADAPTIVE_LIGHT_STROKE_COLOR: UInt32 = 0xE6FFFFFF
let DANMAKU_ADAPTIVE_LIGHT_TEXT_COLOR: UInt32 = 0xFFFFFFFF
let DANMAKU_DEFAULT_STROKE_COLOR: UInt32 = 0xFF000000
private let ADAPTIVE_LIGHT_ENTER_LUMA: Float = 0.62
private let ADAPTIVE_LIGHT_EXIT_LUMA: Float = 0.48

struct DanmakuResolvedPalette: Equatable {
    let textColorOverride: UInt32
    let strokeColor: UInt32
}

enum DanmakuAdaptiveContrastPolicy {
    static func isDanmakuAutoContrastColor(configuredTextColor: Int) -> Bool {
        configuredTextColor == DANMAKU_TEXT_COLOR_AUTO_CONTRAST
    }

    static func resolveDanmakuTextPalette(configuredTextColor: Int, lightBackground: Bool) -> DanmakuResolvedPalette {
        if !isDanmakuAutoContrastColor(configuredTextColor: configuredTextColor) {
            return DanmakuResolvedPalette(textColorOverride: UInt32(bitPattern: Int32(truncatingIfNeeded: configuredTextColor)), strokeColor: DANMAKU_DEFAULT_STROKE_COLOR)
        }
        if lightBackground {
            return DanmakuResolvedPalette(textColorOverride: DANMAKU_ADAPTIVE_DARK_TEXT_COLOR, strokeColor: DANMAKU_ADAPTIVE_LIGHT_STROKE_COLOR)
        }
        return DanmakuResolvedPalette(textColorOverride: DANMAKU_ADAPTIVE_LIGHT_TEXT_COLOR, strokeColor: DANMAKU_DEFAULT_STROKE_COLOR)
    }

    static func resolveDanmakuAdaptiveLuminance(pixels: [UInt32], width: Int, height: Int, displayAreaRatio: Float) -> Float {
        if width <= 0 || height <= 0 || pixels.count < width * height { return 0 }
        let clampedArea = min(max(displayAreaRatio, 0.125), 1)
        let sampledRows = min(max(Int(Float(height) * clampedArea), 1), height)
        let count = width * sampledRows
        var lumaSum: Double = 0
        for i in 0..<count {
            let argb = pixels[i]
            let r = Double((argb >> 16) & 0xFF)
            let g = Double((argb >> 8) & 0xFF)
            let b = Double(argb & 0xFF)
            lumaSum += (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0
        }
        return min(max(Float(lumaSum / Double(max(count, 1))), 0), 1)
    }

    static func resolveDanmakuAdaptiveLightBackground(luminance: Float, previousLightBackground: Bool) -> Bool {
        if !luminance.isFinite { return previousLightBackground }
        if previousLightBackground { return luminance > ADAPTIVE_LIGHT_EXIT_LUMA }
        return luminance >= ADAPTIVE_LIGHT_ENTER_LUMA
    }
}