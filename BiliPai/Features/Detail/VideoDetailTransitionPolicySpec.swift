import Foundation

/// 上游 video/screen/VideoDetailTransitionPolicy.kt 的 Swift 对照：视频详情转场策略（返回封面接管前置延迟 0ms；常驻封面接管深度跨度 0.82；详情评论区页签索引 1；入口入口源路由与活动源路由归一化后相等才算 Miuix 转场源，Miuix 关闭直接 false；视觉资产消费需入口拥有转场且（阶段非 IDLE 或返回手势中或恢复手势中）；飞行重建的源 chrome 绘制在返回/恢复手势中恒真否则阶段非 IDLE；原生封面覆盖仅在宽高均 >1px 时可绘制；穿透飞行媒体到原生列表卡恒 false；强制仅封面返回仅在转场开启且非卡片返回退出进行中时生效）。
let TRANSITION_COVER_TAKEOVER_PRE_BACK_DELAY_MS: Int64 = 0
let TRANSITION_RESIDENT_COVER_DEPTH_SPAN: Float = 0.82
let VIDEO_CONTENT_COMMENT_TAB_INDEX_SPEC = 1

func isVideoDetailEntryActiveTransitionSourceSpec(entrySourceRoute: String?, activeSourceRoute: String?, transitionEnabled: Bool) -> Bool {
    if !transitionEnabled { return false }
    let entry = normalizeTransitionSourceRouteSpec(entrySourceRoute)
    let active = normalizeTransitionSourceRouteSpec(activeSourceRoute)
    guard let e = entry, let a = active else { return false }
    return e == a
}

func normalizeTransitionSourceRouteSpec(_ route: String?) -> String? {
    guard let r = route?.trimmingCharacters(in: .whitespacesAndNewlines), !r.isEmpty else { return nil }
    return r.lowercased()
}

func shouldConsumeVideoTransitionVisualAssetsSpec(entryOwnsTransition: Bool, phaseIsIdle: Bool, isReturnGestureInProgress: Bool, isGestureRestoreInProgress: Bool = false) -> Bool {
    entryOwnsTransition && (!phaseIsIdle || isReturnGestureInProgress || isGestureRestoreInProgress)
}

func shouldDrawFlyingReconstructedSourceChromeSpec(phaseIsIdle: Bool, isReturnGestureInProgress: Bool, isGestureRestoreInProgress: Bool = false) -> Bool {
    if isReturnGestureInProgress || isGestureRestoreInProgress { return true }
    return !phaseIsIdle
}

func shouldDrawNativeCoverOverlaySpec(overlayWidthPx: Float, overlayHeightPx: Float) -> Bool {
    overlayWidthPx > 1 && overlayHeightPx > 1
}

func shouldPunchThroughFlyingMediaToNativeListCardSpec() -> Bool {
    false
}

func resolveForceCoverOnlyForReturnSpec(forceCoverOnlyOnReturn: Bool, transitionEnabled: Bool = true, isCardReturnExitInProgress: Bool = false) -> Bool {
    if !transitionEnabled || isCardReturnExitInProgress { return false }
    return forceCoverOnlyOnReturn
}

func shouldOwnResidentCoverDuringReturnSpec(ownershipKind: String) -> Bool {
    ownershipKind == "RESIDENT"
}

func resolveTransitionBackgroundPhaseIsIdleSpec(phase: String) -> Bool {
    phase == "IDLE"
}

func shouldKeepSourceChromeMountedSpec(phaseIsIdle: Bool) -> Bool {
    !phaseIsIdle
}

func resolveTransitionReturnEasingKindSpec(hasOwner: Bool) -> String {
    hasOwner ? "return" : "enter"
}

func shouldUseLiveReturnMorphSpec(enabled: Bool, ownershipMatches: Bool) -> Bool {
    enabled && ownershipMatches
}

func resolveLiveMorphSecondaryContentAlphaSpec(progress: Float) -> Float {
    min(max(1 - progress, 0), 1)
}

func resolveLiveReturnVisualHandoffAlphaSpec(progress: Float) -> Float {
    min(max(progress, 0), 1)
}

func resolveSharedCoverCacheKeySpec(bvid: String, cid: Int64) -> String {
    "\(bvid):\(cid)"
}

func shouldHandOwnershipToResidentCoverSpec(ownershipKind: String) -> Bool {
    ownershipKind == "RESIDENT"
}

func shouldMarkTransitionInProgressSpec(phaseIsIdle: Bool, gestureInProgress: Bool) -> Bool {
    !phaseIsIdle || gestureInProgress
}

func shouldSkipCoverTakeoverDelaySpec() -> Bool {
    TRANSITION_COVER_TAKEOVER_PRE_BACK_DELAY_MS == 0
}

func resolveReturnCoverDepthFractionSpec(depthPx: Float, spanPx: Float) -> Float {
    guard spanPx > 0 else { return 0 }
    return min(max(depthPx / spanPx, 0), 1)
}

func shouldConsumeEntryTransitionOnBackSpec(entryOwnsTransition: Bool, phaseIsIdle: Bool) -> Bool {
    entryOwnsTransition && !phaseIsIdle
}

func resolveTransitionCommentTabIndexSpec() -> Int {
    VIDEO_CONTENT_COMMENT_TAB_INDEX_SPEC
}

func shouldSuppressParentCoverFlashSpec(parentArmed: Bool, navClockIdle: Bool) -> Bool {
    parentArmed && navClockIdle
}

func shouldShowTransitionPlaceholderWithoutSnapshotSpec(hasSnapshot: Bool) -> Bool {
    !hasSnapshot
}

func resolveTransitionEnterDurationMsFallbackSpec() -> Int {
    320
}

func shouldDelayTransitionCleanupUntilLandedSpec() -> Bool {
    true
}

func shouldReleaseTransitionAssetsOnIdleSpec(phaseIsIdle: Bool, gestureInProgress: Bool) -> Bool {
    phaseIsIdle && !gestureInProgress
}

func resolveTransitionSnapshotLayoutKeySpec(widthPx: Int, heightPx: Int) -> String {
    "\(widthPx)x\(heightPx)"
}

func shouldUseMiuixTransitionSourceSpec(miuixEnabled: Bool) -> Bool {
    miuixEnabled
}