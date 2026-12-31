import Foundation

/// 上游 LargeScreenVideoReturnPolicy.kt 的 Swift 对照：大屏侧栏揭示宽度、返回媒体进度与返回后隐藏条件。
enum VideoCardTransitionBackgroundPhase: Equatable {
    case idle, opening, returning, held
}

enum VideoCardSourceLayout: Equatable {
    case grid, list, other
}

enum LargeScreenVideoReturnPolicy {
    private static func resolveVideoCardDetailChromeAlpha(morphDepthProgress: Float, phase: VideoCardTransitionBackgroundPhase, isReturnGestureInProgress: Bool) -> Float {
        let p = min(max(morphDepthProgress, 0), 1)
        return phase == .returning ? p : 1 - p
    }

    private static func resolveNowPlayingBarMediaLayoutHandoff(_ depth: Float) -> Float {
        min(max(depth, 0), 1)
    }

    private static func resolveVideoDetailMediaLayoutHandoffProgress(morphDepthProgress: Float, phase: VideoCardTransitionBackgroundPhase, isReturnGestureInProgress: Bool, sourceLayout: VideoCardSourceLayout, sourceChromeAlpha: Float?, isCommittedCardReturn: Bool) -> Float {
        let p = min(max(morphDepthProgress, 0), 1)
        if isCommittedCardReturn && phase == .idle { return 1 }
        if let alpha = sourceChromeAlpha, phase == .returning { return min(max(alpha, 0), 1) }
        return p
    }

    static func resolveLargeScreenSidePanelRevealWidthPx(baseWidthPx: Int, windowWidthPx: Int, progress: Float) -> Int {
        let base = max(baseWidthPx, 0)
        let target = max(windowWidthPx, base)
        let p = min(max(progress, 0), 1)
        return Int((Float(base) + Float(target - base) * p).rounded())
    }

    static func resolveLargeScreenVideoReturnMediaProgress(hasLandingGeometry: Bool, phase: VideoCardTransitionBackgroundPhase, isReturning: Bool, isCommittedReturn: Bool, depth: Float, sourceLayout: VideoCardSourceLayout, sourceChromeAlpha: Float? = nil, isNowPlayingBar: Bool = false) -> Float {
        if !hasLandingGeometry { return 0 }
        if isCommittedReturn && phase == .idle { return 1 }
        if isNowPlayingBar && phase == .opening {
            return sourceChromeAlpha ?? (1 - resolveVideoCardDetailChromeAlpha(morphDepthProgress: depth, phase: phase, isReturnGestureInProgress: false))
        }
        if isNowPlayingBar {
            return (isReturning || phase == .returning) ? resolveNowPlayingBarMediaLayoutHandoff(depth) : 0
        }
        return resolveVideoDetailMediaLayoutHandoffProgress(morphDepthProgress: depth, phase: phase, isReturnGestureInProgress: isReturning, sourceLayout: sourceLayout, sourceChromeAlpha: sourceChromeAlpha, isCommittedCardReturn: isCommittedReturn)
    }

    static func shouldHideLargeScreenVideoAfterReturn(isCommittedReturn: Bool, phase: VideoCardTransitionBackgroundPhase) -> Bool {
        isCommittedReturn && phase == .idle
    }
}