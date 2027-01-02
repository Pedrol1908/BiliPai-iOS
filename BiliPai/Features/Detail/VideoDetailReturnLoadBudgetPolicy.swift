import Foundation

/// 上游 video/screen/VideoDetailReturnLoadBudgetPolicy.kt 的 Swift 对照：已结算详情→列表返回的运动预算与视觉相位（LiveMorph 不因性能降级为封面）。
let VIDEO_DETAIL_RETURN_HANDOFF_SETTLE_START: Float = 0.72

enum VideoDetailReturnSessionPhase: String, Equatable {
    case idle = "Idle"
    case preview = "Preview"
    case restoring = "Restoring"
    case commit = "Commit"
    case morph = "Morph"
    case handoff = "Handoff"
    case settle = "Settle"
}

enum VideoDetailReturnPlayerMode: String, Equatable {
    case liveMorph = "LiveMorph"
    case residentCover = "ResidentCover"
}

enum VideoDetailReturnSecondaryContentMode: String, Equatable {
    case keep = "Keep"
    case freeze = "Freeze"
    case detach = "Detach"
}

enum VideoDetailReturnDanmakuMode: String, Equatable {
    case keep = "Keep"
    case pauseHide = "PauseHide"
}

enum VideoDetailReturnOverlayControlsMode: String, Equatable {
    case keep = "Keep"
    case suppress = "Suppress"
}

enum VideoDetailReturnDepthBlurMode: String, Equatable {
    case full = "Full"
    case quantizedLite = "QuantizedLite"
    case scrimOnly = "ScrimOnly"
}

enum VideoDetailReturnHomeHeavyWorkMode: String, Equatable {
    case allow = "Allow"
    case deferToSettle = "DeferToSettle"
}

struct VideoDetailReturnVisualBudget: Equatable {
    var phase: VideoDetailReturnSessionPhase
    var playerMode: VideoDetailReturnPlayerMode
    var secondaryContentMode: VideoDetailReturnSecondaryContentMode
    var danmakuMode: VideoDetailReturnDanmakuMode
    var overlayControlsMode: VideoDetailReturnOverlayControlsMode
    var depthBlurMode: VideoDetailReturnDepthBlurMode
    var homeHeavyWorkMode: VideoDetailReturnHomeHeavyWorkMode
    var allowPlaybackStopIntent: Bool
}

/// 由导航/手势信号解析逻辑相位。
func resolveVideoDetailReturnSessionPhase(isCommittedCardReturn: Bool, isExitTransitionInProgress: Bool, settleProgress: Float, handoffSettleStart: Float = VIDEO_DETAIL_RETURN_HANDOFF_SETTLE_START, isReturnGestureInProgress: Bool = false, isGestureRestoreInProgress: Bool = false) -> VideoDetailReturnSessionPhase {
    if !isCommittedCardReturn {
        if isGestureRestoreInProgress { return .restoring }
        if isReturnGestureInProgress { return .preview }
        return .idle
    }
    let settle = min(max(settleProgress, 0), 1)
    let handoffStart = min(max(handoffSettleStart, 0), 1)
    if !isExitTransitionInProgress && settle >= 1 - 0.001 { return .settle }
    if settle >= handoffStart { return .handoff }
    if settle <= 0.001 { return .commit }
    return .morph
}

/// 已解析的 ownership 优先；未提供时保持旧的首帧推断。
func resolveVideoDetailReturnPlayerMode(hasRenderableLiveFrame: Bool, ownershipIsLiveSurface: Bool? = nil) -> VideoDetailReturnPlayerMode {
    if let isLive = ownershipIsLiveSurface { return isLive ? .liveMorph : .residentCover }
    return hasRenderableLiveFrame ? .liveMorph : .residentCover
}

/// LiveMorph 下 Commit/Morph 必须 false，保证一镜到底 surface；仅 Handoff/Settle 允许停播意图。
func shouldAllowPlaybackStopIntentForReturnBudget(phase: VideoDetailReturnSessionPhase, playerMode: VideoDetailReturnPlayerMode) -> Bool {
    if phase == .preview || phase == .restoring { return false }
    if playerMode != .liveMorph { return phase != .idle }
    switch phase {
    case .handoff, .settle: return true
    default: return false
    }
}

/// 封面接管路径：Commit/Morph 优先 Freeze（保壳尺寸）；alpha 已近 0 时可 Detach。
func resolveVideoDetailReturnSecondaryContentMode(phase: VideoDetailReturnSessionPhase, secondaryContentAlpha: Float, detachAlphaThreshold: Float = 0.02) -> VideoDetailReturnSecondaryContentMode {
    switch phase {
    case .idle, .settle: return .keep
    case .preview, .restoring: return .freeze
    case .commit, .morph, .handoff: return secondaryContentAlpha <= detachAlphaThreshold ? .detach : .freeze
    }
}

func resolveVideoDetailReturnVisualBudget(phase: VideoDetailReturnSessionPhase, hasRenderableLiveFrame: Bool, reduceMotion: Bool = false, secondaryContentAlpha: Float = 1, ownershipIsLiveSurface: Bool? = nil) -> VideoDetailReturnVisualBudget {
    let playerMode = resolveVideoDetailReturnPlayerMode(hasRenderableLiveFrame: hasRenderableLiveFrame, ownershipIsLiveSurface: ownershipIsLiveSurface)
    if phase == .idle {
        return VideoDetailReturnVisualBudget(phase: phase, playerMode: playerMode, secondaryContentMode: .keep, danmakuMode: .keep, overlayControlsMode: .keep, depthBlurMode: reduceMotion ? .scrimOnly : .full, homeHeavyWorkMode: .allow, allowPlaybackStopIntent: false)
    }
    let preserveLiveMorphContentTrees = playerMode == .liveMorph && phase != .settle
    let secondaryMode: VideoDetailReturnSecondaryContentMode = preserveLiveMorphContentTrees ? .keep : resolveVideoDetailReturnSecondaryContentMode(phase: phase, secondaryContentAlpha: secondaryContentAlpha)
    let depthMode: VideoDetailReturnDepthBlurMode = reduceMotion ? .scrimOnly : (phase == .settle ? .full : .quantizedLite)
    let danmakuMode: VideoDetailReturnDanmakuMode = preserveLiveMorphContentTrees ? .keep : (phase == .settle ? .keep : .pauseHide)
    let controlsMode: VideoDetailReturnOverlayControlsMode = preserveLiveMorphContentTrees ? .keep : (phase == .settle ? .keep : .suppress)
    let heavyWork: VideoDetailReturnHomeHeavyWorkMode = phase == .settle ? .allow : .deferToSettle
    return VideoDetailReturnVisualBudget(phase: phase, playerMode: playerMode, secondaryContentMode: secondaryMode, danmakuMode: danmakuMode, overlayControlsMode: controlsMode, depthBlurMode: depthMode, homeHeavyWorkMode: heavyWork, allowPlaybackStopIntent: shouldAllowPlaybackStopIntentForReturnBudget(phase: phase, playerMode: playerMode))
}