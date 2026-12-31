import Foundation

/// 上游 PortraitCommentPresentationPolicy.kt 的 Swift 对照：竖屏评论半屏可见性、播放器缩放/位移变换、下拉关闭与子评论 sheet 高度比例。
private let FULLSCREEN_VIDEO_SUB_REPLY_SHEET_HEIGHT_FRACTION: Float = 1
private let MAIN_COMMENT_SHEET_HEIGHT_FRACTION: Float = 0.60
private let PORTRAIT_COMMENT_EXPANDED_PLAYER_SCALE: Float = 0.58

struct PortraitVideoViewportSize: Equatable {
    let width: Int
    let height: Int
}

func resolvePortraitVideoViewportSize(containerWidth: Int, containerHeight: Int, currentVideoAspect: Float, fillContainer: Bool) -> PortraitVideoViewportSize {
    let safeWidth = max(containerWidth, 1)
    let safeHeight = max(containerHeight, 1)
    if fillContainer { return PortraitVideoViewportSize(width: safeWidth, height: safeHeight) }
    let safeAspect = max(currentVideoAspect, 0.1)
    let containerAspect = Float(safeWidth) / Float(safeHeight)
    if safeAspect > containerAspect {
        let height = min(max(Int((Float(safeWidth) / safeAspect).rounded()), 1), safeHeight)
        return PortraitVideoViewportSize(width: safeWidth, height: height)
    }
    let width = min(max(Int((Float(safeHeight) * safeAspect).rounded()), 1), safeWidth)
    return PortraitVideoViewportSize(width: width, height: safeHeight)
}

struct PortraitCommentSheetVisibility: Equatable {
    let commentSheetVisible: Bool
    let subReplyVisible: Bool
}

struct PortraitCommentPlayerTransform: Equatable {
    let progress: Float
    let scale: Float
    let translationYPx: Float
    let visibleHeightFraction: Float
    let overlayAlpha: Float
    let playerGesturesEnabled: Bool
}

enum PortraitCommentPresentationPolicy {
    static func shouldUseEmbeddedVideoSubReplyPresentation() -> Bool { true }
    static func shouldShowDetachedVideoSubReplySheet(useEmbeddedPresentation: Bool) -> Bool { !useEmbeddedPresentation }
    static func shouldOpenPortraitCommentReplyComposer() -> Bool { true }
    static func shouldOpenPortraitCommentThreadDetail(useEmbeddedPresentation: Bool) -> Bool { true }
    static func resolvePortraitCommentHostMainSheetVisible(commentSheetVisible: Bool, subReplyVisible: Bool) -> Bool { commentSheetVisible || subReplyVisible }

    static func resolvePortraitCommentSheetVisibility(active: Bool, commentSheetVisible: Bool, subReplyVisible: Bool) -> PortraitCommentSheetVisibility {
        PortraitCommentSheetVisibility(commentSheetVisible: active && commentSheetVisible, subReplyVisible: active && subReplyVisible)
    }

    static func resolvePortraitCommentExpandedPlayerScale(commentSheetVisible: Bool) -> Float {
        resolvePortraitCommentExpandedPlayerScale(commentVisibilityProgress: commentSheetVisible ? 1 : 0)
    }

    static func resolvePortraitCommentExpandedPlayerScale(commentVisibilityProgress: Float) -> Float {
        resolvePortraitCommentPlayerTransform(commentVisibilityProgress: commentVisibilityProgress).scale
    }

    static func resolvePortraitOverlayExpandedPlayerScale(containerHeightPx: Int, containerWidthPx: Int, currentVideoAspect: Float, viewportVerticalOffsetPx: Float, fillContainer: Bool, visibleHeightFraction: Float, fitToAvailableBand: Bool, fallbackScale: Float = PORTRAIT_COMMENT_EXPANDED_PLAYER_SCALE) -> Float {
        if !fitToAvailableBand || containerHeightPx <= 0 { return min(max(fallbackScale, 0.32), 1) }
        let videoHeightPx = resolvePortraitCommentVideoHeightBeforeTransformPx(containerWidthPx: containerWidthPx, containerHeightPx: containerHeightPx, currentVideoAspect: currentVideoAspect, fillContainer: fillContainer)
        let availableHeightPx = max(min(max(visibleHeightFraction, 0), 1) * Float(containerHeightPx), 1)
        if videoHeightPx <= 1 { return min(max(fallbackScale, 0.32), 1) }
        let fit = (availableHeightPx * 0.92) / videoHeightPx
        return min(max(fit, 0.32), 1)
    }

    static func resolvePortraitCommentPlayerTransform(commentVisibilityProgress: Float, containerHeightPx: Int = 1, containerWidthPx: Int = 0, currentVideoAspect: Float = 0, viewportVerticalOffsetPx: Float = 0, fillContainer: Bool = false, commentSheetHeightFraction: Float = MAIN_COMMENT_SHEET_HEIGHT_FRACTION, fitToAvailableBand: Bool = false) -> PortraitCommentPlayerTransform {
        let progress = containerHeightPx > 0 ? min(max(commentVisibilityProgress, 0), 1) : 0
        let sheetFraction = min(max(commentSheetHeightFraction, 0), 1)
        let visibleHeightFraction = min(max(1 - sheetFraction * progress, 0), 1)
        let expandedScale = resolvePortraitOverlayExpandedPlayerScale(containerHeightPx: containerHeightPx, containerWidthPx: containerWidthPx, currentVideoAspect: currentVideoAspect, viewportVerticalOffsetPx: viewportVerticalOffsetPx, fillContainer: fillContainer, visibleHeightFraction: min(max(1 - sheetFraction, 0), 1), fitToAvailableBand: fitToAvailableBand)
        let scale = 1 - ((1 - expandedScale) * progress)
        var translationYPx: Float = 0
        if containerHeightPx > 0 {
            let visibleBottomPx = visibleHeightFraction * Float(containerHeightPx)
            let videoBottomPx = resolvePortraitCommentVideoBottomBeforeTransformPx(containerWidthPx: containerWidthPx, containerHeightPx: containerHeightPx, currentVideoAspect: currentVideoAspect, viewportVerticalOffsetPx: viewportVerticalOffsetPx, fillContainer: fillContainer)
            let targetTranslationPx = visibleBottomPx - videoBottomPx * scale
            let collapsedTranslationPx = Float(containerHeightPx) - videoBottomPx
            translationYPx = targetTranslationPx - collapsedTranslationPx * (1 - progress)
        }
        return PortraitCommentPlayerTransform(progress: progress, scale: scale, translationYPx: translationYPx, visibleHeightFraction: visibleHeightFraction, overlayAlpha: min(max(1 - progress, 0), 1), playerGesturesEnabled: progress <= 0.001)
    }

    private static func resolvePortraitCommentVideoHeightBeforeTransformPx(containerWidthPx: Int, containerHeightPx: Int, currentVideoAspect: Float, fillContainer: Bool) -> Float {
        if containerWidthPx <= 0 || containerHeightPx <= 0 || currentVideoAspect <= 0 { return max(Float(containerHeightPx), 1) }
        return max(Float(resolvePortraitVideoViewportSize(containerWidth: containerWidthPx, containerHeight: containerHeightPx, currentVideoAspect: currentVideoAspect, fillContainer: fillContainer).height), 1)
    }

    private static func resolvePortraitCommentVideoBottomBeforeTransformPx(containerWidthPx: Int, containerHeightPx: Int, currentVideoAspect: Float, viewportVerticalOffsetPx: Float, fillContainer: Bool) -> Float {
        if containerWidthPx <= 0 || containerHeightPx <= 0 || currentVideoAspect <= 0 { return Float(containerHeightPx) }
        let viewportSize = resolvePortraitVideoViewportSize(containerWidth: containerWidthPx, containerHeight: containerHeightPx, currentVideoAspect: currentVideoAspect, fillContainer: fillContainer)
        return Float(containerHeightPx) / 2 + viewportVerticalOffsetPx + Float(viewportSize.height) / 2
    }

    static func resolvePortraitCommentVisibilityProgress(sheetOffsetPx: Float, sheetHeightPx: Float) -> Float {
        if sheetHeightPx <= 0 { return 1 }
        return min(max(1 - (max(sheetOffsetPx, 0) / sheetHeightPx), 0), 1)
    }

    static func shouldDismissPortraitCommentSheetByDrag(sheetOffsetPx: Float, sheetHeightPx: Float, dismissThresholdFraction: Float = 0.22) -> Bool {
        if sheetHeightPx <= 0 { return false }
        return sheetOffsetPx >= sheetHeightPx * max(dismissThresholdFraction, 0)
    }

    static func resolveVideoSubReplySheetMaxHeightFraction(screenHeightPx: Int = 0, topReservedPx: Int = 0) -> Float {
        let reservedTopPx = max(topReservedPx, 0)
        if shouldUseEmbeddedVideoSubReplyPresentation() && reservedTopPx == 0 { return MAIN_COMMENT_SHEET_HEIGHT_FRACTION }
        if screenHeightPx <= 0 { return FULLSCREEN_VIDEO_SUB_REPLY_SHEET_HEIGHT_FRACTION }
        if reservedTopPx == 0 { return FULLSCREEN_VIDEO_SUB_REPLY_SHEET_HEIGHT_FRACTION }
        let availableHeightPx = max(screenHeightPx - reservedTopPx, 0)
        if availableHeightPx == 0 { return FULLSCREEN_VIDEO_SUB_REPLY_SHEET_HEIGHT_FRACTION }
        return min(max(Float(availableHeightPx) / Float(screenHeightPx), 0), FULLSCREEN_VIDEO_SUB_REPLY_SHEET_HEIGHT_FRACTION)
    }

    static func resolveVideoSubReplySheetScrimAlpha() -> Float { 0 }
}