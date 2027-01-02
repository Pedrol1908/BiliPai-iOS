import Foundation

/// 上游 home/components/cards/VideoCardScrollLiteVisualPolicy.kt 的 Swift 对照：滚动精简模式视觉、返回上下文判定、来源卡可见透明度与横卡 chrome 位移。
struct VideoCardScrollLiteVisualPolicySpec: Equatable {
    var coverShadowElevationDp: Float
    var showCoverGradientMask: Bool
    var showHistoryProgressBar: Bool
    var showCompactStatsOnCover: Bool
    var showSecondaryStatsRow: Bool
}

func resolveVideoCardScrollLiteVisualPolicy(scrollLiteModeEnabled: Bool, compactStatsOnCover: Bool) -> VideoCardScrollLiteVisualPolicySpec {
    VideoCardScrollLiteVisualPolicySpec(coverShadowElevationDp: 0, showCoverGradientMask: compactStatsOnCover, showHistoryProgressBar: !scrollLiteModeEnabled, showCompactStatsOnCover: compactStatsOnCover, showSecondaryStatsRow: !compactStatsOnCover)
}

func shouldEnableVideoCardCoverCrossfade(isScrollInProgress: Bool, isReturningFromDetail: Bool, useCoverSharedBounds: Bool, isSharedReturnTarget: Bool) -> Bool {
    !isSharedReturnTarget && !isScrollInProgress && !isReturningFromDetail && !useCoverSharedBounds
}

func shouldPinVideoCardCoverForSharedReturn(isSharedReturnTarget: Bool) -> Bool {
    isSharedReturnTarget
}

/// Miuix predictive return may enter its settle while the legacy clock still reports HELD.
func isVideoCardFlyingReturnContext(isReturningFromDetail: Bool, isVideoCardReturnGestureInProgress: Bool, transitionBackgroundPhase: VideoCardTransitionBackgroundPhase, isSharedTransitionActive: Bool, transitionBackgroundProgress: Float) -> Bool {
    let nonOpeningMorphActive = transitionBackgroundPhase != .opening && (isSharedTransitionActive || min(max(transitionBackgroundProgress, 0), 1) < 0.999)
    return isReturningFromDetail || isVideoCardReturnGestureInProgress || transitionBackgroundPhase == .returning || nonOpeningMorphActive
}

/// 飞行入口持有 morph 时列表卡封面保持 0，避免双图；整卡回退时直接显示。
func resolveHomeCardStationaryRevealAlpha(isReturnContext: Bool, preferWholeCardReturn: Bool, transitionBackgroundPhase: VideoCardTransitionBackgroundPhase, isVideoCardReturnGestureInProgress: Bool, isSharedTransitionActive: Bool, transitionBackgroundProgress: Float) -> Float {
    if preferWholeCardReturn { return 1 }
    let covering = transitionBackgroundPhase == .opening || transitionBackgroundPhase == .returning || (transitionBackgroundPhase == .idle && transitionBackgroundProgress > 0.001 && !isVideoCardReturnGestureInProgress) || transitionBackgroundPhase == .held
    if !covering { return 1 }
    if isSharedTransitionActive { return 0 }
    switch transitionBackgroundPhase {
    case .opening, .returning, .held: return 0
    case .idle: return 1
    }
}

func resolveHomeCardReturnSourceVisualAlpha(useCardContainerSharedBounds: Bool, isSharedMorphSourceCard: Bool, isReturningFromDetail: Bool, transitionBackgroundPhase: VideoCardTransitionBackgroundPhase, isVideoCardReturnGestureInProgress: Bool, isSharedTransitionActive: Bool = false, transitionBackgroundProgress: Float, preferWholeCardReturn: Bool = false) -> Float {
    if !useCardContainerSharedBounds || !isSharedMorphSourceCard { return 1 }
    let isReturnContext = isVideoCardFlyingReturnContext(isReturningFromDetail: isReturningFromDetail, isVideoCardReturnGestureInProgress: isVideoCardReturnGestureInProgress, transitionBackgroundPhase: transitionBackgroundPhase, isSharedTransitionActive: isSharedTransitionActive, transitionBackgroundProgress: transitionBackgroundProgress)
    return resolveHomeCardStationaryRevealAlpha(isReturnContext: isReturnContext, preferWholeCardReturn: preferWholeCardReturn, transitionBackgroundPhase: transitionBackgroundPhase, isVideoCardReturnGestureInProgress: isVideoCardReturnGestureInProgress, isSharedTransitionActive: isSharedTransitionActive, transitionBackgroundProgress: transitionBackgroundProgress)
}

struct HorizontalCardChromeMotionFrame: Equatable {
    var alpha: Float
    var translationProgress: Float
}

/// 横卡 chrome 与 shell 共用主进度：打开前 28% 上移并淡出；返回时不再额外位移。
func resolveHorizontalCardChromeMotionFrame(useCardContainerSharedBounds: Bool, isSharedMorphSourceCard: Bool, isReturningFromDetail: Bool = false, transitionBackgroundPhase: VideoCardTransitionBackgroundPhase = .idle, isVideoCardReturnGestureInProgress: Bool = false, isSharedTransitionActive: Bool = false, transitionBackgroundProgress: Float = 0, isQuickReturnFromDetail: Bool = false, preferWholeCardReturn: Bool = false) -> HorizontalCardChromeMotionFrame {
    if !useCardContainerSharedBounds || !isSharedMorphSourceCard { return HorizontalCardChromeMotionFrame(alpha: 1, translationProgress: 0) }
    if preferWholeCardReturn { return HorizontalCardChromeMotionFrame(alpha: 1, translationProgress: 0) }
    let progress = min(max(transitionBackgroundProgress, 0), 1)
    let returning = isReturningFromDetail || isVideoCardReturnGestureInProgress || transitionBackgroundPhase == .returning || transitionBackgroundPhase == .held
    if returning { return HorizontalCardChromeMotionFrame(alpha: 1, translationProgress: 0) }
    if transitionBackgroundPhase == .idle { return HorizontalCardChromeMotionFrame(alpha: 1, translationProgress: 0) }
    let fadeEnd: Float = 0.28
    let t = min(progress / fadeEnd, 1)
    return HorizontalCardChromeMotionFrame(alpha: 1 - t, translationProgress: isQuickReturnFromDetail ? 0 : t)
}