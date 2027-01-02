import Foundation

/// 上游 video/ui/overlay/VideoMiniPlayerMotion.kt 的 Swift 对照：小窗转场动画（84/200/700/300/500ms 超时、960 帧边上限、100ms 最小时长、0.82 手势上限与 0.04 立即预览阈值）。
let MINI_FRAME_CAPTURE_TIMEOUT_MS: Int64 = 84
let MINI_LAYOUT_TIMEOUT_MS: Int64 = 200
let WINDOW_RETURN_FIRST_DRAW_TIMEOUT_MS: Int64 = 700
let MINI_MORPH_DURATION_MS: Int64 = 300
let FULLSCREEN_LAYOUT_TIMEOUT_MS: Int64 = 500
let MAX_MORPH_FRAME_EDGE = 960
let MIN_MINI_MORPH_DURATION_MS: Int64 = 100
let MAX_GESTURE_FRACTION: Float = 0.82
let RESTORED_GESTURE_THRESHOLD: Float = 0.002
let PREVIEW_IMMEDIATE_START_THRESHOLD: Float = 0.04
let PREVIEW_CATCH_UP_DURATION_MS: Int64 = 72

struct MiniPlayerMotionTargetSpec: Equatable {
    var left: Float; var top: Float; var right: Float; var bottom: Float
    var cornerRadiusPx: Float
    var rotationDegrees: Float = 0
}

func interpolateMiniPlayerTarget(_ from: MiniPlayerMotionTargetSpec, to other: MiniPlayerMotionTargetSpec, fraction: Float) -> MiniPlayerMotionTargetSpec {
    if fraction == 0 { return from }
    if fraction == 1 { return other }
    func lerp(_ a: Float, _ b: Float) -> Float { a + (b - a) * fraction }
    return MiniPlayerMotionTargetSpec(left: lerp(from.left, other.left), top: lerp(from.top, other.top), right: lerp(from.right, other.right), bottom: lerp(from.bottom, other.bottom), cornerRadiusPx: lerp(from.cornerRadiusPx, other.cornerRadiusPx), rotationDegrees: lerp(from.rotationDegrees, other.rotationDegrees))
}

func resolveMiniMorphDurationMs(baseDurationMs: Int64, gestureFraction: Float) -> Int64 {
    max(Int64(Double(baseDurationMs) * Double(1 - min(max(gestureFraction, 0), MAX_GESTURE_FRACTION))), MIN_MINI_MORPH_DURATION_MS)
}

func shouldStartMiniPreviewImmediately(gestureFraction: Float) -> Bool { gestureFraction >= PREVIEW_IMMEDIATE_START_THRESHOLD }

func clampMiniMorphFrameEdge(_ edge: Int) -> Int { min(max(edge, 1), MAX_MORPH_FRAME_EDGE) }