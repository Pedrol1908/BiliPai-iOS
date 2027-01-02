import Foundation

/// 上游 video/ambient/PlayerAmbientGlow.kt 的 Swift 对照：播放器氛围光（33.3ms 帧步进、200ms 失败淡出、全屏 0.16 边缘采样、内联 10–22% 内缩条与 8 边几何）。
let AMBIENT_TRANSITION_FRAME_STEP_NS: Int64 = 33_333_333
let FULLSCREEN_EDGE_SAMPLE_DEPTH: Float = 0.16
let AMBIENT_BLEND_BUFFER_SLOTS = 3

func computeAmbientTransitionProgress(drawTimeMs: Int64, frameAtMs: Int64, transitionMs: Int64, hasPrevious: Bool, motionAllowed: Bool) -> Float {
    if !hasPrevious || !motionAllowed || transitionMs <= 0 { return 1 }
    let raw = Float(drawTimeMs - frameAtMs) / Float(transitionMs)
    return min(max(raw, 0), 1)
}

func computeAmbientFailureFactor(drawTimeMs: Int64, failureFadeAtMs: Int64?, motionAllowed: Bool) -> Float {
    guard let start = failureFadeAtMs else { return 1 }
    if !motionAllowed { return 0 }
    return 1 - min(max(Float(drawTimeMs - start) / 200, 0), 1)
}

struct AmbientGlowInsetsSpec: Equatable { var left: Float; var top: Float; var right: Float; var bottom: Float }
struct AmbientEdgeGeometrySpec: Equatable { var x: Float; var y: Float; var width: Float; var height: Float; var sourceX: Float; var sourceY: Float; var sourceWidth: Float; var sourceHeight: Float; var flipX: Bool; var flipY: Bool }

func computeAmbientEdgeGeometriesSpec(videoX: Float, videoY: Float, videoWidth: Float, videoHeight: Float, insets: AmbientGlowInsetsSpec, fullscreen: Bool) -> [AmbientEdgeGeometrySpec] {
    let l = videoX, t = videoY, r = videoX + videoWidth, b = videoY + videoHeight
    let sl = insets.left, st = insets.top, sr = insets.right, sb = insets.bottom
    var result: [AmbientEdgeGeometrySpec] = []
    func addEdge(_ x: Float, _ y: Float, _ w: Float, _ h: Float, _ sx: Float, _ sy: Float, _ sw: Float, _ sh: Float, _ fx: Bool, _ fy: Bool) {
        if w <= 0 || h <= 0 { return }
        result.append(AmbientEdgeGeometrySpec(x: x, y: y, width: w, height: h, sourceX: sx, sourceY: sy, sourceWidth: sw, sourceHeight: sh, flipX: fx, flipY: fy))
    }
    if fullscreen {
        let d = FULLSCREEN_EDGE_SAMPLE_DEPTH
        addEdge(l, t - st, r - l, st, 0, 0, 1, d, false, true)
        addEdge(l, b, r - l, sb, 0, 1 - d, 1, d, false, true)
        addEdge(l - sl, t, sl, b - t, 0, 0, d, 1, true, false)
        addEdge(r, t, sr, b - t, 1 - d, 0, d, 1, true, false)
        addEdge(l - sl, t - st, sl, st, 0, 0, d, d, true, true)
        addEdge(r, t - st, sr, st, 1 - d, 0, d, d, true, true)
        addEdge(l - sl, b, sl, sb, 0, 1 - d, d, d, true, true)
        addEdge(r, b, sr, sb, 1 - d, 1 - d, d, d, true, true)
    } else {
        addEdge(l, t - st, r - l, st, 0.22, 0.10, 0.56, 0.12, false, false)
        addEdge(l, b, r - l, sb, 0.22, 0.78, 0.56, 0.12, false, false)
        addEdge(l - sl, t, sl, b - t, 0.10, 0.22, 0.12, 0.56, false, false)
        addEdge(r, t, sr, b - t, 0.78, 0.22, 0.12, 0.56, false, false)
        addEdge(l - sl, t - st, sl, st, 0.10, 0.10, 0.12, 0.12, false, false)
        addEdge(r, t - st, sr, st, 0.78, 0.10, 0.12, 0.12, false, false)
        addEdge(l - sl, b, sl, sb, 0.10, 0.78, 0.12, 0.12, false, false)
        addEdge(r, b, sr, sb, 0.78, 0.78, 0.12, 0.12, false, false)
    }
    return result
}