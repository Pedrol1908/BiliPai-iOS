import Foundation

/// 上游 video/danmaku/DanmakuConfig.kt 的 Swift 对照：弹幕配置默认值、渲染参数换算、显示区域/行数预算与滚动时长。
let DANMAKU_DEFAULT_OPACITY: Float = 0.8
let DANMAKU_DEFAULT_FONT_SCALE: Float = 1.0
let DANMAKU_DEFAULT_FONT_WEIGHT: Int = 5
let DANMAKU_DEFAULT_SPEED: Float = 1.0
let DANMAKU_DEFAULT_SCROLL_DURATION_SECONDS: Float = 8.0
let DANMAKU_DEFAULT_DISPLAY_AREA: Float = 0.5
let DANMAKU_DEFAULT_LINE_HEIGHT: Float = 1.2
let DANMAKU_DEFAULT_STROKE_WIDTH: Float = 1.5
let DANMAKU_DEFAULT_STATIC_DURATION_SECONDS: Float = 4.0
let DANMAKU_DEFAULT_DUPLICATE_MERGE_WINDOW_MS: Int64 = 15_000
let DANMAKU_DEFAULT_DUPLICATE_MERGE_COUNT_THRESHOLD = 2
private let DANMAKU_BASE_TEXT_SIZE_DP: Float = 15
private let DANMAKU_FULLSCREEN_TEXT_SIZE_DP: Float = 18

struct DanmakuConfigViewport: Equatable {
    var widthPx: Int = 1080
    var heightPx: Int = 1920
    var density: Float = 3
    var fillDisplayArea: Bool = false
}

struct DanmakuTextPalette: Equatable {
    var strokeColor: Int
    var textColorOverride: Int
}

struct DanmakuResolvedRenderConfig: Equatable {
    var alpha: Int
    var textSizePx: Float
    var fontWeight: Int
    var strokeWidthPx: Float
    var adaptiveStrokeColor: Bool
    var scrollDurationMs: Int64
    var lineHeightPx: Float
    var lineMarginPx: Float
    var lineCount: Int
    var topMarginPx: Int
    var bottomMarginPx: Float
    var pinnedDurationMs: Int64
    var textColorOverride: Int
}

struct DanmakuPlayerConfig: Equatable {
    var isEnabled: Bool = true
    var opacity: Float = DANMAKU_DEFAULT_OPACITY
    var fontScale: Float = DANMAKU_DEFAULT_FONT_SCALE
    var fontWeight: Int = DANMAKU_DEFAULT_FONT_WEIGHT
    var speedFactor: Float = DANMAKU_DEFAULT_SPEED
    var scrollDurationSeconds: Float = DANMAKU_DEFAULT_SCROLL_DURATION_SECONDS
    var displayAreaRatio: Float = DANMAKU_DEFAULT_DISPLAY_AREA
    var lineHeight: Float = DANMAKU_DEFAULT_LINE_HEIGHT
    var strokeEnabled: Bool = true
    var strokeWidth: Float = DANMAKU_DEFAULT_STROKE_WIDTH
    var darkBgAdaptiveStroke: Bool = false
    var textColor: Int = 0
    var adaptiveLightBackground: Bool = false
    var staticDurationSeconds: Float = DANMAKU_DEFAULT_STATIC_DURATION_SECONDS
    var scrollFixedVelocity: Bool = false
    var staticDanmakuToScroll: Bool = false
    var massiveMode: Bool = false
    var mergeDuplicates: Bool = true
    var duplicateMergeWindowMs: Int64 = DANMAKU_DEFAULT_DUPLICATE_MERGE_WINDOW_MS
    var duplicateMergeCountThreshold: Int = DANMAKU_DEFAULT_DUPLICATE_MERGE_COUNT_THRESHOLD
    var duplicateSuppressThreshold: Int = 0
    var allowScroll: Bool = true
    var allowTop: Bool = true
    var allowBottom: Bool = true
    var allowColorful: Bool = true
    var allowSpecial: Bool = true
    var weightFilterLevel: Int = 0
    var blockedRules: [String] = []
    var smartOcclusionEnabled: Bool = false
    var topMarginPx: Int = 0
    var hotBarReservedHeightPx: Float = 0

    func resolveRenderConfig(viewport: DanmakuConfigViewport, isFullscreen: Bool) -> DanmakuResolvedRenderConfig {
        let viewHeight = viewport.heightPx
        let resolvedTextSize = resolveDanmakuTextSizePx(density: viewport.density, fontScale: fontScale, isFullscreen: isFullscreen)
        let resolvedStrokeWidth = strokeEnabled ? resolveDanmakuStrokeWidthPx(density: viewport.density, strokeWidth: strokeWidth) : 0
        let layerLineHeightPx = resolveDanmakuLayerLineHeightPx(fontSize: resolvedTextSize, lineHeightMultiplier: lineHeight)
        let scrollDuration = resolveDanmakuScrollDurationMillis(scrollDurationSeconds: scrollDurationSeconds, speedFactor: speedFactor, scrollFixedVelocity: scrollFixedVelocity, viewportWidthPx: viewport.widthPx)
        let areaRatio = resolveEffectiveDanmakuDisplayAreaRatio(displayAreaRatio: displayAreaRatio, fillDisplayArea: viewport.fillDisplayArea)
        let hotBarSpace = resolveDanmakuHotBarReservedHeightPx(requestedHeightPx: hotBarReservedHeightPx, viewportHeightPx: viewHeight)
        let topMargin = hotBarSpace
        let visibleHeightPx = viewHeight > 0 ? max(Float(viewHeight) * areaRatio - topMargin, 0) : 0
        let maxLines = (viewHeight > 0 && hotBarSpace > 0 && visibleHeightPx <= 0) ? 0 : resolveDanmakuVisibleLineCount(visibleHeightPx: visibleHeightPx, areaRatioHint: areaRatio, fontSize: resolvedTextSize, strokeWidth: resolvedStrokeWidth, strokeEnabled: strokeEnabled, lineHeight: lineHeight, massiveMode: massiveMode)
        let bottomInset = viewHeight > 0 ? Float(viewHeight) * (1 - areaRatio) : 0
        let pinnedDuration = resolveDanmakuPinnedDurationMillis(staticDurationSeconds: staticDurationSeconds)
        let palette = resolveDanmakuTextPalette(configuredTextColor: textColor, lightBackground: adaptiveLightBackground)
        return DanmakuResolvedRenderConfig(alpha: Int(opacity * 255), textSizePx: resolvedTextSize, fontWeight: fontWeight, strokeWidthPx: resolvedStrokeWidth, adaptiveStrokeColor: darkBgAdaptiveStroke, scrollDurationMs: scrollDuration, lineHeightPx: layerLineHeightPx, lineMarginPx: 0, lineCount: maxLines, topMarginPx: Int(topMargin), bottomMarginPx: bottomInset, pinnedDurationMs: pinnedDuration, textColorOverride: palette.textColorOverride)
    }
}

func resolveEffectiveDanmakuDisplayAreaRatio(displayAreaRatio: Float, fillDisplayArea: Bool) -> Float {
    fillDisplayArea ? 1 : min(max(displayAreaRatio, 0.1), 1)
}

/// Logical-pixel baselines matching PiliPlus; neither depends on the picture box or app UI scale.
func resolveDanmakuTextSizePx(density: Float, fontScale: Float, isFullscreen: Bool) -> Float {
    let baseSizeDp = isFullscreen ? DANMAKU_FULLSCREEN_TEXT_SIZE_DP : DANMAKU_BASE_TEXT_SIZE_DP
    return baseSizeDp * density * min(max(fontScale, 0.5), 2.5)
}

func resolveDanmakuStrokeWidthPx(density: Float, strokeWidth: Float) -> Float {
    max(strokeWidth, 0) * density
}

func resolveDanmakuScrollDurationMillis(scrollDurationSeconds: Float, speedFactor: Float, scrollFixedVelocity: Bool, viewportWidthPx: Int) -> Int64 {
    let baseDurationMillis = Int64(min(max(scrollDurationSeconds, 1), 50) * 1000)
    let scaledBySpeed = Float(baseDurationMillis) / min(max(speedFactor, 0.5), 3.0)
    let viewportFactor: Float = (scrollFixedVelocity && viewportWidthPx > 0) ? min(max(Float(viewportWidthPx) / 1080, 0.75), 2.5) : 1.0
    return max(Int64(scaledBySpeed * viewportFactor), 1)
}

func resolveDanmakuLayerLineHeightPx(fontSize: Float, lineHeightMultiplier: Float) -> Float {
    fontSize * min(max(lineHeightMultiplier, 1), 3)
}

func resolveDanmakuPinnedDurationMillis(staticDurationSeconds: Float) -> Int64 {
    Int64(min(max(staticDurationSeconds, 1), 50) * 1000)
}

func resolveDanmakuHotBarReservedHeightPx(requestedHeightPx: Float, viewportHeightPx: Int) -> Float {
    if !requestedHeightPx.isFinite { return 0 }
    return min(max(requestedHeightPx, 0), Float(max(viewportHeightPx, 0)))
}

func resolveDanmakuFallbackMaxLines(_ areaRatioHint: Float) -> Int {
    max(Int(min(max(areaRatioHint, 0.1), 1) * 12), 2)
}

func resolveDanmakuMinimumVisibleLines(_ areaRatioHint: Float) -> Int {
    areaRatioHint <= 0.25 ? 2 : 3
}

func resolveDanmakuVisibleLineCount(visibleHeightPx: Float, areaRatioHint: Float, fontSize: Float, strokeWidth: Float, strokeEnabled: Bool, lineHeight: Float, massiveMode: Bool) -> Int {
    if visibleHeightPx <= 0 { return resolveDanmakuFallbackMaxLines(areaRatioHint) }
    let lineHeightMultiplier = min(max(lineHeight, 1), 3)
    let estimatedLineHeight = (fontSize + (strokeEnabled ? strokeWidth : 0) + 12) * lineHeightMultiplier
    let estimatedLines = estimatedLineHeight > 0 ? Int(visibleHeightPx / estimatedLineHeight) : 0
    let minLines = resolveDanmakuMinimumVisibleLines(areaRatioHint)
    let resolvedLines = max(estimatedLines, minLines)
    let requestedLines = massiveMode ? min(Int64(resolvedLines) * 2, 40) : Int64(resolvedLines)
    let engineLineHeight = resolveDanmakuLayerLineHeightPx(fontSize: fontSize, lineHeightMultiplier: lineHeightMultiplier)
    let maxLinesByBudget: Int
    if visibleHeightPx >= engineLineHeight && engineLineHeight > 0 {
        maxLinesByBudget = Int((visibleHeightPx - engineLineHeight) / engineLineHeight) + 1
    } else {
        maxLinesByBudget = 0
    }
    return Int(min(requestedLines, Int64(maxLinesByBudget)))
}

func resolveDanmakuTextPalette(configuredTextColor: Int, lightBackground: Bool) -> DanmakuTextPalette {
    if configuredTextColor == 0 {
        return DanmakuTextPalette(strokeColor: lightBackground ? 0x000000 : 0xFFFFFF, textColorOverride: 0)
    }
    if configuredTextColor == 1 {
        return DanmakuTextPalette(strokeColor: lightBackground ? 0x000000 : 0xFFFFFF, textColorOverride: lightBackground ? 0x000000 : 0xFFFFFF)
    }
    return DanmakuTextPalette(strokeColor: 0x000000, textColorOverride: configuredTextColor)
}