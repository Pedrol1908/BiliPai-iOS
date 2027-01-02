import Foundation

/// 上游 video/ui/components/VideoCommentSheetHost.kt 的 Swift 对照：评论区宿主（主表/楼中楼/隐藏三态、0.60 高度分数与 0.5 遮罩、预测返回三级目标、拖动/关闭阈值 0.98、宿主与拖动进度合成）。
let COMMENT_SHEET_HOST_MAIN_HEIGHT_FRACTION: Float = 0.60
let COMMENT_SHEET_HOST_MAIN_SCRIM_ALPHA: Float = 0.5

enum VideoCommentSheetHostContentSpec: Equatable {
    case hidden
    case mainList
    case threadDetail
}

enum VideoCommentPredictiveBackTargetSpec: Equatable {
    case closeConversation
    case closeThread
    case dismissSheet
}

struct VideoCommentSheetOverlayVisualSpec: Equatable {
    let presentationProgress: Float
    let surfaceType: String
    let blurActive: Bool
    let maxScrimAlpha: Float
}

func resolveVideoCommentSheetHostContentSpec(mainSheetVisible: Bool, subReplyVisible: Bool) -> VideoCommentSheetHostContentSpec {
    if subReplyVisible { return .threadDetail }
    if mainSheetVisible { return .mainList }
    return .hidden
}

func resolveVideoCommentSheetHostHeightFractionSpec(hostContent: VideoCommentSheetHostContentSpec, threadDetailFraction: Float) -> Float {
    switch hostContent {
    case .mainList: return COMMENT_SHEET_HOST_MAIN_HEIGHT_FRACTION
    case .threadDetail: return threadDetailFraction
    case .hidden: return 0
    }
}

func resolveVideoCommentSheetHostHeightPxSpec(hostContent: VideoCommentSheetHostContentSpec, hostHeightPx: Int, threadDetailFraction: Float) -> Int {
    if hostHeightPx <= 0 { return 0 }
    let fraction: Float
    switch hostContent {
    case .mainList: fraction = COMMENT_SHEET_HOST_MAIN_HEIGHT_FRACTION
    case .threadDetail: fraction = threadDetailFraction
    case .hidden: return 0
    }
    let raw = Int((Float(hostHeightPx) * fraction).rounded())
    return min(max(raw, 0), hostHeightPx)
}

func resolveVideoCommentSheetHostScrimAlphaSpec(mainSheetVisible: Bool, subReplyScrimAlpha: Float) -> Float {
    mainSheetVisible ? COMMENT_SHEET_HOST_MAIN_SCRIM_ALPHA : subReplyScrimAlpha
}

func shouldApplyVideoCommentThreadStatusBarPaddingSpec(mainSheetVisible: Bool, topReservedPx: Int = 0) -> Bool {
    !mainSheetVisible && topReservedPx <= 0
}

func resolveVideoCommentPredictiveBackTargetSpec(subReplyVisible: Bool, conversationActive: Bool) -> VideoCommentPredictiveBackTargetSpec {
    if subReplyVisible && conversationActive { return .closeConversation }
    if subReplyVisible { return .closeThread }
    return .dismissSheet
}

func resolveVideoCommentPredictiveBackProgressSpec(inProgress: Bool, progress: Float) -> Float {
    if !inProgress { return 0 }
    return min(max(progress, 0), 1)
}

func resolveCommentThreadPredictiveBackOffsetYSpec(progress: Float, heightPx: Float) -> Float {
    min(max(progress, 0), 1) * heightPx
}

func resolveCommentThreadCoveredBlurProgressSpec(threadBackProgress: Float) -> Float {
    let coveredDepth = 1 - min(max(threadBackProgress, 0), 1)
    return coveredDepth * coveredDepth
}

func shouldInitializeVideoCommentSheetHostSpec(mainSheetVisible: Bool, forceInitialize: Bool) -> Bool {
    mainSheetVisible || forceInitialize
}

func shouldDismissVideoCommentSheetHostOnBackdropTapSpec(mainSheetVisible: Bool) -> Bool {
    mainSheetVisible
}

func shouldInterceptVideoCommentSheetHostBackdropTapSpec(mainSheetVisible: Bool) -> Bool {
    mainSheetVisible
}

func shouldHandleVideoCommentSheetVerticalDragSpec(dragAmountPx: Float, currentOffsetPx: Float) -> Bool {
    dragAmountPx > 0 || currentOffsetPx > 0
}

func resolveVideoCommentSheetDragTargetOffsetSpec(currentOffsetPx: Float, dragAmountPx: Float) -> Float {
    max(currentOffsetPx + dragAmountPx, 0)
}

func resolveVideoCommentSheetDragStartOffsetSpec(renderedOffsetPx: Float, targetOffsetPx: Float) -> Float {
    max(max(renderedOffsetPx, targetOffsetPx), 0)
}

func resolvePortraitCommentDismissDragTargetOffsetSpec(sheetHeightPx: Float) -> Float {
    max(sheetHeightPx, 0)
}

func shouldCompletePortraitCommentDismissDragSettlingSpec(sheetOffsetPx: Float, sheetHeightPx: Float) -> Bool {
    if sheetHeightPx <= 0 { return true }
    return sheetOffsetPx >= sheetHeightPx * 0.98
}

func resolveVideoCommentSheetDragVisibilityProgressSpec(hostContent: VideoCommentSheetHostContentSpec, mainSheetVisible: Bool, isDismissDragSettling: Bool, portraitDragVisibility: Float, hostVisibilityProgress: Float, isDragDismissExitPending: Bool = false) -> Float {
    if (hostContent != .hidden && mainSheetVisible) || isDismissDragSettling {
        return portraitDragVisibility
    }
    if hostContent == .threadDetail && !mainSheetVisible { return 1 }
    if hostContent == .hidden && hostVisibilityProgress > 0 {
        return isDragDismissExitPending ? 0 : min(max(hostVisibilityProgress, 0), 1)
    }
    return 0
}

func resolveVideoCommentSheetPresentationProgressSpec(hostVisibilityProgress: Float, dragVisibilityProgress: Float, preferDragProgress: Bool = false, predictiveBackProgress: Float = 0) -> Float {
    let hostProgress = min(max(hostVisibilityProgress, 0), 1)
    let dragProgress = min(max(dragVisibilityProgress, 0), 1)
    let presentationProgress: Float
    if preferDragProgress {
        presentationProgress = dragProgress
    } else if dragProgress <= 0.001 {
        presentationProgress = 0
    } else if dragProgress + 0.001 >= hostProgress {
        presentationProgress = hostProgress
    } else {
        presentationProgress = min(max(hostProgress * dragProgress, 0), 1)
    }
    return presentationProgress * (1 - min(max(predictiveBackProgress, 0), 1))
}

func resolveVideoCommentSheetHostOverlayVisualSpec(mainSheetVisible: Bool, presentationProgress: Float, subReplyScrimAlpha: Float, maxScrimAlphaOverride: Float? = nil) -> VideoCommentSheetOverlayVisualSpec {
    VideoCommentSheetOverlayVisualSpec(presentationProgress: min(max(presentationProgress, 0), 1), surfaceType: "BOTTOM_SHEET", blurActive: mainSheetVisible, maxScrimAlpha: maxScrimAlphaOverride ?? resolveVideoCommentSheetHostScrimAlphaSpec(mainSheetVisible: mainSheetVisible, subReplyScrimAlpha: subReplyScrimAlpha))
}