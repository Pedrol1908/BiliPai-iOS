import Foundation

/// 上游 video/ambient/AmbientFrameController.kt 的 Swift 对照：环境光帧控制器（源捕获需挂载且宽高>0；TextureView 仅在可用时取帧；SurfaceView 需 surface 有效并在不可取消区等待 PixelCopy 完成，结果非 SUCCESS 返回 nil；复用同尺寸 ARGB_8888 缓冲并在释放时回收；演示状态含前后帧对、visible/requiredRefresh/epoch/layoutEnabled/内联与视频窗口矩形/可见性门控/透明度默认 0.30/宽高比默认 16:9/失败淡出时间戳；clear 递增 epoch 清帧与淡出；claimBinding 记录归属，releaseBinding 仅在归属匹配时清空门控与矩形并返回 true；采样门控 active 且（播放中或刷新代数变化）才唤醒；循环内非活跃时释放会话并释放源；失败累计 3 次才进入 2000ms 退避并清帧回调 null，否则 100ms 重试；尺寸变化或刷新代数变化时丢弃旧帧；坐标移动时 delay 16ms 重采；分析图长边取 ambientSampleEdge（glass/glow/saving 推导），黑边分析与模糊在 <=96 边小图上进行，GPU 模糊 API34+ 且一次失败后锁回 CPU；帧转场默认 120ms）。
let AMBIENT_DEFAULT_TRANSITION_MS: Int64 = 120
let AMBIENT_DEFAULT_OPACITY: Float = 0.30
let AMBIENT_DEFAULT_ASPECT_RATIO: Float = 16.0 / 9.0
let AMBIENT_ANALYSIS_MAX_EDGE_LONG: Int = 96
let AMBIENT_FAILURE_BACKOFF_MS: Int64 = 2000
let AMBIENT_FAILURE_RETRY_DELAY_MS: Int64 = 100
let AMBIENT_FAILURE_THRESHOLD = 3
let AMBIENT_MOVED_RETRY_DELAY_MS: Int64 = 16
let AMBIENT_GPU_BLUR_MIN_SDK = 34

struct AmbientRenderFrameSpec: Equatable {
    var rawKey: String
    var glowKey: String
    var atMs: Int64
    var transitionMs: Int64 = 120
    var refreshGeneration: Int = 0
    var videoBoundsKey: String? = nil
}

struct AmbientPresentationStateSpec: Equatable {
    var previous: AmbientRenderFrameSpec? = nil
    var current: AmbientRenderFrameSpec? = nil
    var visible: Bool = false
    var requiredRefresh: Int = 0
    var epoch: Int64 = 0
    var layoutEnabled: Bool = false
    var inlineBoundsKey: String? = nil
    var visibilityGatePass: Bool = true
    var videoBoundsRevision: Int = 0
    var opacity: Float = 0.30
    var aspectRatio: Float = 16.0 / 9.0
    var failureFadeAt: Int64? = nil
}

struct AmbientRunPolicySpec: Equatable {
    var active: Bool = false
    var glow: Bool = false
    var playing: Bool = false
    var saving: Bool = false
    var refreshGeneration: Int = 0
    var diagnosticLogging: Bool = false
    var glass: Bool = false
}

func canCaptureAmbientFrameSpec(attachedToWindow: Bool, width: Int, height: Int) -> Bool {
    attachedToWindow && width > 0 && height > 0
}

func shouldSampleAmbientFrameSpec(active: Bool, playing: Bool, refreshGeneration: Int, lastRefresh: Int) -> Bool {
    active && (playing || refreshGeneration != lastRefresh)
}

func resolveAmbientFailureThresholdReachedSpec(failures: Int) -> Bool {
    failures >= AMBIENT_FAILURE_THRESHOLD
}

func resolveAmbientFailureDelayMsSpec(failures: Int) -> Int64 {
    failures >= AMBIENT_FAILURE_THRESHOLD ? AMBIENT_FAILURE_BACKOFF_MS : AMBIENT_FAILURE_RETRY_DELAY_MS
}

func shouldDiscardAmbientFrameSpec(generationMatches: Bool, policyActive: Bool, refreshGenerationMatches: Bool, boundsStable: Bool) -> Bool {
    if !generationMatches { return true }
    if !policyActive { return true }
    if !refreshGenerationMatches { return true }
    return !boundsStable
}

func shouldClearAmbientRenderedStateOnFailureSpec(failures: Int) -> Bool {
    failures >= AMBIENT_FAILURE_THRESHOLD
}

func shouldReleaseGpuBlurSessionSpec(policyActive: Bool) -> Bool {
    !policyActive
}

func shouldTryAmbientGpuBlurSpec(sdkInt: Int, gpuBlurEnabled: Bool) -> Bool {
    sdkInt >= AMBIENT_GPU_BLUR_MIN_SDK && gpuBlurEnabled
}

func resolveAmbientPresentationClearSpec(_ state: AmbientPresentationStateSpec) -> AmbientPresentationStateSpec {
    var next = state
    next.epoch += 1
    next.previous = nil
    next.current = nil
    next.failureFadeAt = nil
    return next
}

func resolveAmbientReleaseBindingSpec(_ state: AmbientPresentationStateSpec, ownerMatches: Bool) -> (released: Bool, state: AmbientPresentationStateSpec) {
    if !ownerMatches { return (false, state) }
    var next = state
    next.visibilityGatePass = false
    next.visible = false
    next.layoutEnabled = false
    next.inlineBoundsKey = nil
    return (true, next)
}

func resolveAmbientSampleEdgeOutputSpec(edge: Int, width: Int, height: Int) -> (maskWidth: Int, maskHeight: Int) {
    // 实际取边由 upstream ambientSampleSize 计算，此处保留长边上限与至少 1 的契约。
    let longEdge = max(min(width, height), 1)
    let scale = min(Float(edge) / Float(longEdge), 1)
    return (max(Int(Float(width) * scale), 1), max(Int(Float(height) * scale), 1))
}

func resolveAmbientFrameTransitionMsSpec() -> Int64 {
    AMBIENT_DEFAULT_TRANSITION_MS
}

func resolveAmbientPresentationOpacitySpec() -> Float {
    AMBIENT_DEFAULT_OPACITY
}

func resolveAmbientPresentationAspectRatioSpec() -> Float {
    AMBIENT_DEFAULT_ASPECT_RATIO
}

func shouldLogAmbientDiagnosticsSpec(diagnosticLogging: Bool) -> Bool {
    diagnosticLogging
}

func resolveAmbientFailureFadeAtSpec(structuredAtMs: Int64, failures: Int) -> Int64? {
    failures >= AMBIENT_FAILURE_THRESHOLD ? structuredAtMs : nil
}

func shouldKeepAmbientFrameAfterCaptureSpec(captureSucceeded: Bool) -> Bool {
    captureSucceeded
}

func resolveAmbientSourceNullBoundsSpec(attached: Bool, width: Int, height: Int) -> Bool {
    !canCaptureAmbientFrameSpec(attachedToWindow: attached, width: width, height: height)
}