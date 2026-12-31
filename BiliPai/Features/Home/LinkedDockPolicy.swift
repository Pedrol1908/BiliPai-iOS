import Foundation

/// 上游 LinkedDockPolicy.kt 的 Swift 对照：联动底栏玻璃/搜索显隐、相位状态机与几何布局。
enum LinkedDockPhase: Equatable {
    case expanded, playback, compact, search
}

struct LinkedDockGeometry: Equatable {
    let searchWidth: Int
    let audioWidth: Int
    let audioX: Int
    let audioY: Int
    let top: Int
    let height: Int
}

enum LinkedDockPolicy {
    static func resolveLinkedDockGlassHandoffProgress(mergeProgress: Float) -> Float {
        let progress = min(max(mergeProgress / 0.34, 0), 1)
        return progress * progress * progress
    }

    static func resolveLinkedDockDetachedSearchAlpha(mergeProgress: Float, searchProgress: Float, searchInsideDock: Bool) -> Float {
        if !searchInsideDock { return 1 }
        let raw = max(mergeProgress, searchProgress)
        let t = min(max((raw - 0.08) / 0.28, 0), 1)
        let inv = 1 - t
        return 1 - inv * inv * inv
    }

    static func shouldExpandPlaybackFromSearch(phase: LinkedDockPhase, hasAudio: Bool) -> Bool {
        hasAudio && phase == .search
    }

    static func accumulateDockScroll(previous: Float, delta: Float) -> Float {
        previous * delta < 0 ? delta : previous + delta
    }

    static func shouldUseScrollCompactNavigation(enabled: Bool, hasAudio: Bool, retainingAudio: Bool, searchMergeEnabled: Bool = false) -> Bool {
        enabled && !hasAudio && !retainingAudio && !searchMergeEnabled
    }

    static func resolveScrollCompactIntent(accumulatedPx: Float, thresholdPx: Float) -> Bool? {
        if accumulatedPx >= thresholdPx { return true }
        if accumulatedPx <= -thresholdPx { return false }
        return nil
    }

    static func resolveLinkedDockScrollPhase(accumulatedPx: Float, thresholdPx: Float, hasAudio: Bool, searchEnabled: Bool, mergeOnScrollDownEnabled: Bool) -> LinkedDockPhase? {
        if accumulatedPx <= -thresholdPx { return .expanded }
        if accumulatedPx >= thresholdPx && mergeOnScrollDownEnabled && (hasAudio || searchEnabled) {
            return resolveLinkedDockRestingPhase(collapseRequested: true, hasAudio: hasAudio, searchMergeEnabled: searchEnabled)
        }
        return nil
    }

    static func resolveLinkedDockRestingPhase(collapseRequested: Bool, hasAudio: Bool, searchMergeEnabled: Bool = false) -> LinkedDockPhase {
        if !collapseRequested { return .expanded }
        if hasAudio { return .playback }
        if searchMergeEnabled { return .compact }
        return .expanded
    }

    static func resolveLinkedDockPhaseOnAudioChange(currentPhase: LinkedDockPhase, hasAudio: Bool, searchMergeEnabled: Bool = false) -> LinkedDockPhase {
        if !hasAudio && currentPhase == .playback { return .expanded }
        if !hasAudio && currentPhase == .compact && !searchMergeEnabled { return .expanded }
        if hasAudio && currentPhase == .compact { return .playback }
        return currentPhase
    }

    static func resolveLinkedDockInitialPhase(currentItem: BottomNavItem, collapseRequested: Bool, hasAudio: Bool, savedPhase: LinkedDockPhase? = nil, searchMergeEnabled: Bool = false) -> LinkedDockPhase {
        if let savedPhase = savedPhase { return resolveLinkedDockPhaseOnAudioChange(currentPhase: savedPhase, hasAudio: hasAudio, searchMergeEnabled: searchMergeEnabled) }
        if currentItem == .home { return .expanded }
        return resolveLinkedDockRestingPhase(collapseRequested: collapseRequested, hasAudio: hasAudio, searchMergeEnabled: searchMergeEnabled)
    }

    static func shouldEnableLinkedDockBackHandler(phase: LinkedDockPhase, isTopLevelDestination: Bool) -> Bool {
        isTopLevelDestination && phase == .search
    }

    static func resolveLinkedDockPhaseOnSearchDismiss(hasAudio: Bool, previousPhase: LinkedDockPhase? = nil, searchMergeEnabled: Bool = false) -> LinkedDockPhase {
        let previous = previousPhase ?? (hasAudio ? .playback : .expanded)
        return resolveLinkedDockPhaseOnAudioChange(currentPhase: previous, hasAudio: hasAudio, searchMergeEnabled: searchMergeEnabled)
    }

    static func shouldResetLinkedDockSearchQuery(phase: LinkedDockPhase) -> Bool { phase != .search }

    static func resolveLinkedDockNavigationX(maximumWidth: Int, navigationWidth: Int, button: Int, gap: Int, searchEnabled: Bool, searchInsideDock: Bool = false) -> Int {
        let safeMaximumWidth = max(maximumWidth, 0)
        let searchReservation = (searchEnabled && !searchInsideDock) ? max(button, 0) + max(gap, 0) : 0
        let clusterWidth = min(max(navigationWidth, 0) + searchReservation, safeMaximumWidth)
        return max((safeMaximumWidth - clusterWidth) / 2, 0)
    }

    static func resolveLinkedDockSearchX(maximumWidth: Int, navigationWidth: Int, searchWidth: Int, button: Int, gap: Int, mergeProgress: Float, searchProgress: Float, searchInsideDock: Bool = false) -> Int {
        let navX = resolveLinkedDockNavigationX(maximumWidth: maximumWidth, navigationWidth: navigationWidth, button: button, gap: gap, searchEnabled: true, searchInsideDock: searchInsideDock)
        let startX = searchInsideDock ? max(navX + max(navigationWidth, 0) - max(button, 0), 0) : navX + max(navigationWidth, 0) + max(gap, 0)
        let endX = max(maximumWidth - searchWidth, 0)
        let expansionProgress = min(max(max(mergeProgress, searchProgress), 0), 1)
        return Int((Float(startX) + Float(endX - startX) * expansionProgress).rounded())
    }

    static func resolveLinkedDockGeometry(width: Int, button: Int, barHeight: Int, gap: Int, hasAudio: Bool, searchEnabled: Bool, mergeProgress: Float, searchProgress: Float, verticalGap: Int? = nil, presenceProgress: Float = 1) -> LinkedDockGeometry {
        let merge = min(max(mergeProgress, 0), 1)
        let search = min(max(searchProgress, 0), 1)
        let presence = min(max(presenceProgress, 0), 1)
        let vGap = verticalGap ?? gap
        let top = Int((Float(hasAudio ? barHeight + vGap : 0) * (1 - merge)).rounded())
        let searchWidth: Int
        if !searchEnabled { searchWidth = 0 } else {
            let raw = Float(button) + (Float(width - button * (hasAudio ? 3 : 2) - gap * (hasAudio ? 2 : 1))) * search
            searchWidth = min(max(Int(raw.rounded()), button), max(width - button, 0))
        }
        let playbackGap = gap
        let compactAudioWidth = max(width - button - searchWidth - playbackGap * (searchEnabled ? 2 : 1), 0)
        let targetAudioWidth = hasAudio ? Int((Float(width) + (Float(compactAudioWidth - width)) * merge).rounded()) : 0
        let audioWidth = Int((Float(targetAudioWidth) * presence).rounded())
        let audioX = Int((Float(button + playbackGap) * merge).rounded()) + targetAudioWidth - audioWidth
        return LinkedDockGeometry(searchWidth: searchWidth, audioWidth: audioWidth, audioX: audioX, audioY: 0, top: top, height: top + barHeight)
    }

    static func shouldLinkedDockAvoidIme(phase: LinkedDockPhase, isTopLevelDestination: Bool) -> Bool {
        isTopLevelDestination && phase == .search
    }
}