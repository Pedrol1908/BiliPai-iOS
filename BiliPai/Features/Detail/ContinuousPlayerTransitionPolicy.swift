import Foundation

/// 上游 ContinuousPlayerTransitionPolicy.kt 的 Swift 对照：连续全屏过渡相位/方向请求状态机。
enum ContinuousPlayerTransitionPhase: Equatable {
    case inline, awaitingLandscape, fullscreen, awaitingPortrait, collapsing
}

enum ContinuousPlayerOrientationRequest: Equatable {
    case none, landscape, portrait
}

enum ContinuousPlayerTransitionEvent: Equatable {
    case toggle, exitFullscreen, enterFullscreen, enterPortraitFullscreen, collapseFinished
    case orientationChanged(isLandscape: Bool)
}

struct ContinuousPlayerTransitionDecision: Equatable {
    let phase: ContinuousPlayerTransitionPhase
    var orientationRequest: ContinuousPlayerOrientationRequest = .none
}

enum ContinuousPlayerTransitionPolicy {
    static func shouldKeepContinuousPlayerEnterPhaseWhilePortrait(phase: ContinuousPlayerTransitionPhase, isLandscape: Bool) -> Bool {
        !isLandscape && phase == .awaitingLandscape
    }

    static func resolveSettledContinuousPlayerPhase(isFullscreenMode: Bool, isLandscape: Bool) -> ContinuousPlayerTransitionPhase {
        isFullscreenMode && isLandscape ? .fullscreen : .inline
    }

    static func reduceContinuousPlayerTransition(phase: ContinuousPlayerTransitionPhase, event: ContinuousPlayerTransitionEvent) -> ContinuousPlayerTransitionDecision {
        switch event {
        case .enterFullscreen:
            return ContinuousPlayerTransitionDecision(phase: .awaitingLandscape, orientationRequest: .landscape)
        case .enterPortraitFullscreen:
            return ContinuousPlayerTransitionDecision(phase: .awaitingPortrait, orientationRequest: .portrait)
        case .toggle:
            switch phase {
            case .inline, .collapsing:
                return ContinuousPlayerTransitionDecision(phase: .awaitingLandscape, orientationRequest: .landscape)
            case .awaitingLandscape, .fullscreen:
                return ContinuousPlayerTransitionDecision(phase: .awaitingPortrait, orientationRequest: .portrait)
            case .awaitingPortrait:
                return ContinuousPlayerTransitionDecision(phase: .awaitingPortrait, orientationRequest: .portrait)
            }
        case .exitFullscreen:
            if phase == .collapsing { return ContinuousPlayerTransitionDecision(phase: phase) }
            return ContinuousPlayerTransitionDecision(phase: .awaitingPortrait, orientationRequest: .portrait)
        case .collapseFinished:
            return phase == .collapsing ? ContinuousPlayerTransitionDecision(phase: .inline) : ContinuousPlayerTransitionDecision(phase: phase)
        case .orientationChanged(let isLandscape):
            if isLandscape && phase == .awaitingLandscape { return ContinuousPlayerTransitionDecision(phase: .fullscreen) }
            if isLandscape && phase != .fullscreen && phase != .awaitingPortrait { return ContinuousPlayerTransitionDecision(phase: .fullscreen) }
            if !isLandscape && phase == .awaitingPortrait { return ContinuousPlayerTransitionDecision(phase: .collapsing) }
            if !isLandscape && (phase == .fullscreen || phase == .awaitingLandscape) { return ContinuousPlayerTransitionDecision(phase: .collapsing) }
            return ContinuousPlayerTransitionDecision(phase: phase)
        }
    }
}