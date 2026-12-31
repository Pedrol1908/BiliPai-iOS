import Foundation

/// 上游 halcyon/PlayerLyricPerspective.kt 的 Swift 对照：歌词 3D 透视/弧形滚轮布局档位与逐行变换计算。
let PLAYER_LYRIC_ALIGN_START = 0
let PLAYER_LYRIC_ALIGN_LEFT = PLAYER_LYRIC_ALIGN_START
let PLAYER_LYRIC_ALIGN_CENTER = 1
let PLAYER_LYRIC_ALIGN_RIGHT = 2
let HALCYON_DEFAULT_PERSPECTIVE_ANGLE = 25

enum ArcLyricsCurveDirection: Equatable {
    case left, right
    var directionSign: Float { self == .left ? -1 : 1 }
}

func isUltraWideLandscapePlayerLayout(screenWidthDp: Int, screenHeightDp: Int) -> Bool {
    if screenHeightDp <= 0 || screenWidthDp <= 0 { return false }
    if screenWidthDp <= screenHeightDp { return false }
    return Float(screenWidthDp) / Float(screenHeightDp) >= 2.1
}

struct ArcLyricViewportProfile: Equatable {
    var maxRotationZDeg: Float
    var maxRotationXDeg: Float
    var baseRotationYDeg: Float
    var arcCurveIndentDp: Float
    var curveDirectionSign: Float = -1
    var minScale: Float
    var primaryTextSizeSp: Float
    var secondaryTextSizeSp: Float
    var lineSpacingDp: Int
    var focusOffsetRatio: Float
    var horizontalPaddingStartDp: Int
    var horizontalPaddingEndDp: Int
    var topContentPaddingDp: Int
    var bottomContentPaddingDp: Int
    var applySystemBarInsets: Bool
}

func resolveArcLyricViewportProfile(layout: MusicPlayerLayout, widthDp: Int, heightDp: Int, fullScreenLyrics: Bool, tiltScale: Float = 1.0, curveDirection: ArcLyricsCurveDirection = .left) -> ArcLyricViewportProfile {
    let clampedScale = min(max(tiltScale, 0.5), 1.5)
    let base: ArcLyricViewportProfile
    switch layout {
    case .expandedSplit:
        let large = widthDp >= 840
        base = ArcLyricViewportProfile(maxRotationZDeg: large ? 11 : 9.5, maxRotationXDeg: large ? 16 : 14, baseRotationYDeg: large ? -8 : -6, arcCurveIndentDp: large ? 14 : 10, minScale: 0.85, primaryTextSizeSp: large ? 30 : 27, secondaryTextSizeSp: large ? 16 : 15, lineSpacingDp: large ? 22 : 18, focusOffsetRatio: 0.46, horizontalPaddingStartDp: 16, horizontalPaddingEndDp: large ? 32 : 24, topContentPaddingDp: 48, bottomContentPaddingDp: 72, applySystemBarInsets: false)
    case .tabletop, .compactLandscape:
        let short = heightDp < 440
        base = ArcLyricViewportProfile(maxRotationZDeg: short ? 7 : 8.5, maxRotationXDeg: short ? 11 : 13, baseRotationYDeg: -5.5, arcCurveIndentDp: short ? 6 : 9, minScale: 0.86, primaryTextSizeSp: short ? 22 : 24, secondaryTextSizeSp: 13, lineSpacingDp: short ? 14 : 16, focusOffsetRatio: 0.44, horizontalPaddingStartDp: 16, horizontalPaddingEndDp: 22, topContentPaddingDp: 24, bottomContentPaddingDp: 32, applySystemBarInsets: false)
    default:
        let narrow = widthDp < 380
        base = ArcLyricViewportProfile(maxRotationZDeg: narrow ? 7 : 8.5, maxRotationXDeg: narrow ? 10 : 12, baseRotationYDeg: -4, arcCurveIndentDp: narrow ? 5 : 8, minScale: 0.86, primaryTextSizeSp: narrow ? 24 : 26, secondaryTextSizeSp: 14, lineSpacingDp: 19, focusOffsetRatio: fullScreenLyrics ? 0.43 : 0.40, horizontalPaddingStartDp: narrow ? 20 : 24, horizontalPaddingEndDp: narrow ? 22 : 28, topContentPaddingDp: 64, bottomContentPaddingDp: fullScreenLyrics ? 196 : 72, applySystemBarInsets: true)
    }
    let resolvedIndent = min(base.arcCurveIndentDp * clampedScale, 20)
    let leftEdgeGuard = curveDirection == .left ? Int(ceil(resolvedIndent * 1.5625)) + 12 : base.horizontalPaddingStartDp
    var result = base
    result.maxRotationZDeg = min(base.maxRotationZDeg * clampedScale, 15)
    result.maxRotationXDeg = min(base.maxRotationXDeg * clampedScale, 22)
    result.baseRotationYDeg = max(base.baseRotationYDeg * clampedScale, -11)
    result.arcCurveIndentDp = resolvedIndent
    result.curveDirectionSign = curveDirection.directionSign
    result.horizontalPaddingStartDp = max(base.horizontalPaddingStartDp, leftEdgeGuard)
    return result
}

struct ArcLyricTransform: Equatable {
    let rotationZ: Float
    let rotationX: Float
    let rotationY: Float
    let scale: Float
    let translationXDp: Float
    let alpha: Float
}

func resolveArcLyricTransform(normalizedOffset: Float, reduceMotion: Bool = false, maxRotationZDeg: Float = 11, maxRotationXDeg: Float = 18, baseRotationYDeg: Float = -8, arcCurveIndentDp: Float = 14, curveDirectionSign: Float = -1, minScale: Float = 0.84) -> ArcLyricTransform {
    let d = min(max(normalizedOffset, -1.25), 1.25)
    let absD = abs(d)
    let edgeDistance = max(absD - 0.25, 0)
    let alpha = min(max(1 - edgeDistance * 0.52, 0.48), 1)
    if reduceMotion {
        return ArcLyricTransform(rotationZ: 0, rotationX: 0, rotationY: 0, scale: 1, translationXDp: 0, alpha: alpha)
    }
    return ArcLyricTransform(rotationZ: d * maxRotationZDeg, rotationX: -d * maxRotationXDeg, rotationY: baseRotationYDeg, scale: min(max(1 - absD * (1 - minScale), minScale), 1), translationXDp: curveDirectionSign * (d * d) * arcCurveIndentDp, alpha: alpha)
}