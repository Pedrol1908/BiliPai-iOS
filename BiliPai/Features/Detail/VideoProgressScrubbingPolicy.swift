import Foundation

/// 上游 video/ui/overlay/VideoProgressScrubbingPolicy.kt 的 Swift 对照：进度条精准拖动（上滑阈值/4 倍精度）、相对拖动锚点、边界重锚与吸附点解析。
struct VideoProgressScrubbingConfig: Equatable {
    var fineScrubbingEnabled: Bool = true
    var snapAndOriginCancelEnabled: Bool = true
    var relativeDragEnabled: Bool = false
}

enum ProgressScrubSnapKind: String, Equatable {
    case none = "NONE", originCancel = "ORIGIN_CANCEL", chapter = "CHAPTER", peakHighlight = "PEAK_HIGHLIGHT"
}

struct ProgressScrubSnapPoint: Equatable {
    var positionMs: Int64
    var kind: ProgressScrubSnapKind
    var label: String
}

struct ProgressScrubResolution: Equatable {
    var positionMs: Int64
    var fineScrubbingActive: Bool
    var snapKind: ProgressScrubSnapKind
    var snapLabel: String? = nil
    var cancelledAtOrigin: Bool = false
}

struct JumpAheadCandidate: Equatable {
    var targetPositionMs: Int64
    var label: String
    var isChapter: Bool
}

let FINE_SCRUB_ENTER_UPWARD_DP: Float = 36
let FINE_SCRUB_EXIT_UPWARD_DP: Float = 12
let FINE_SCRUB_SENSITIVITY_FACTOR: Float = 0.25

func resolveFineScrubbingActive(currentlyActive: Bool, enabled: Bool, upwardDragPx: Float, enterThresholdPx: Float, exitThresholdPx: Float) -> Bool {
    if !enabled { return false }
    return currentlyActive ? upwardDragPx > exitThresholdPx : upwardDragPx >= enterThresholdPx
}

func resolveFineScrubPositionMs(anchorPositionMs: Int64, anchorTouchX: Float, currentTouchX: Float, containerWidthPx: Float, durationMs: Int64) -> Int64 {
    if durationMs <= 0 || containerWidthPx <= 0 { return max(anchorPositionMs, 0) }
    let deltaFraction = Double((currentTouchX - anchorTouchX) / containerWidthPx)
    // 精准时间轴将全宽映射缩小为 25%（4 倍精度），长视频更精细、短视频也保留可控跨度。
    let effectiveWindowMs = max(Double(durationMs) * Double(FINE_SCRUB_SENSITIVITY_FACTOR), Double(min(Float(durationMs), 60_000)))
    let target = Double(anchorPositionMs) + deltaFraction * effectiveWindowMs
    return min(max(Int64(target.rounded()), 0), durationMs)
}

struct RelativeScrubStep: Equatable {
    var positionMs: Int64
    var nextAnchorPositionMs: Int64
    var nextAnchorTouchX: Float
}

func resolveSeekPositionFromTouch(touchX: Float, containerWidthPx: Float, durationMs: Int64) -> Int64 {
    if durationMs <= 0 || containerWidthPx <= 0 { return 0 }
    let fraction = min(max(touchX / containerWidthPx, 0), 1)
    return min(max(Int64(Double(fraction) * Double(durationMs)), 0), durationMs)
}

func resolveProgressDragStartPositionMs(relativeDragEnabled: Bool, originPositionMs: Int64, touchX: Float, containerWidthPx: Float, durationMs: Int64) -> Int64 {
    if durationMs <= 0 { return 0 }
    if relativeDragEnabled { return min(max(originPositionMs, 0), durationMs) }
    return resolveSeekPositionFromTouch(touchX: touchX, containerWidthPx: containerWidthPx, durationMs: durationMs)
}

func resolveRelativeScrubStep(anchorPositionMs: Int64, anchorTouchX: Float, currentTouchX: Float, containerWidthPx: Float, durationMs: Int64) -> RelativeScrubStep {
    if durationMs <= 0 { return RelativeScrubStep(positionMs: 0, nextAnchorPositionMs: 0, nextAnchorTouchX: currentTouchX) }
    let safeAnchorMs = min(max(anchorPositionMs, 0), durationMs)
    if containerWidthPx <= 0 { return RelativeScrubStep(positionMs: safeAnchorMs, nextAnchorPositionMs: safeAnchorMs, nextAnchorTouchX: currentTouchX) }
    let deltaFraction = Double((currentTouchX - anchorTouchX) / containerWidthPx)
    let unclamped = Double(safeAnchorMs) + deltaFraction * Double(durationMs)
    let clamped = min(max(Int64(unclamped.rounded()), 0), durationMs)
    if Double(clamped) <= 0 || unclamped <= 0 || unclamped >= Double(durationMs) {
        // 边界处重锚，反向拖动立即响应，无越界死区。
        return RelativeScrubStep(positionMs: clamped, nextAnchorPositionMs: clamped, nextAnchorTouchX: currentTouchX)
    }
    return RelativeScrubStep(positionMs: clamped, nextAnchorPositionMs: safeAnchorMs, nextAnchorTouchX: anchorTouchX)
}

private func hasLeftOriginThreshold(_ positionMs: Int64, originMs: Int64, durationMs: Int64) -> Bool {
    if durationMs <= 0 { return false }
    return abs(positionMs - originMs) >= max(durationMs / 100, 1)
}

/// 解析吸附与回原点取消：先匹配在阈值内最近的章节/峰值吸附点，再检查拖回原点取消。
func resolveProgressScrubTarget(rawTargetPositionMs: Int64, originPositionMs: Int64, durationMs: Int64, hasLeftOrigin: Bool, fineScrubbingActive: Bool, snapAndOriginCancelEnabled: Bool, snapPoints: [ProgressScrubSnapPoint], snapThresholdMs: Int64 = 1_200) -> ProgressScrubResolution {
    if durationMs <= 0 { return ProgressScrubResolution(positionMs: 0, fineScrubbingActive: fineScrubbingActive, snapKind: .none) }
    var positionMs = min(max(rawTargetPositionMs, 0), durationMs)
    var snapKind: ProgressScrubSnapKind = .none
    var snapLabel: String? = nil
    var cancelled = false
    if snapAndOriginCancelEnabled {
        if hasLeftOrigin, abs(positionMs - originPositionMs) <= snapThresholdMs {
            positionMs = originPositionMs
            snapKind = .originCancel
            cancelled = true
        } else if let nearest = snapPoints.filter({ $0.kind == .chapter || $0.kind == .peakHighlight }).min(by: { abs($0.positionMs - positionMs) < abs($1.positionMs - positionMs) }), abs(nearest.positionMs - positionMs) <= snapThresholdMs {
            positionMs = min(max(nearest.positionMs, 0), durationMs)
            snapKind = nearest.kind
            snapLabel = nearest.label
        }
    }
    return ProgressScrubResolution(positionMs: positionMs, fineScrubbingActive: fineScrubbingActive, snapKind: snapKind, snapLabel: snapLabel, cancelledAtOrigin: cancelled)
}

struct ProgressScrubStartResult: Equatable { var targetPositionMs: Int64 }

struct ProgressScrubUpdateResult: Equatable {
    var targetPositionMs: Int64
    var fineScrubbingActive: Bool
    var enteredFineScrubbing: Bool
    var snapLabel: String?
    var enteredNewSnap: Bool
    var cancelledAtOrigin: Bool
}

final class ProgressScrubSession {
    private var dragStartPositionMs: Int64 = 0
    private var originPositionMs: Int64 = 0
    private var latestDragPositionMs: Int64 = 0
    private var dragStartY: Float = 0
    private var lastTouchX: Float = 0
    private var fineActive = false
    private var disabledFineAttempt = false
    private var fineAnchorPosMs: Int64 = 0
    private var fineAnchorTouchX: Float = 0
    private var relativeDragActive = false
    private var reanchoredAfterFineExit = false
    private var relativeAnchorPosMs: Int64 = 0
    private var relativeAnchorTouchX: Float = 0
    private var hasLeftOrigin = false
    private var cancelledAtOrigin = false
    private var lastSnapKind: ProgressScrubSnapKind = .none
    private var lastSnapPositionMs: Int64 = -1

    func start(originPositionMs: Int64, touchX: Float, touchY: Float, containerWidthPx: Float, durationMs: Int64, relativeDragEnabled: Bool) -> ProgressScrubStartResult {
        let safeOrigin = min(max(originPositionMs, 0), max(durationMs, 0))
        let target = resolveProgressDragStartPositionMs(relativeDragEnabled: relativeDragEnabled, originPositionMs: safeOrigin, touchX: touchX, containerWidthPx: containerWidthPx, durationMs: durationMs)
        self.originPositionMs = safeOrigin
        dragStartPositionMs = target
        latestDragPositionMs = target
        dragStartY = touchY
        lastTouchX = touchX
        fineActive = false
        disabledFineAttempt = false
        fineAnchorPosMs = target
        fineAnchorTouchX = touchX
        relativeDragActive = relativeDragEnabled
        reanchoredAfterFineExit = false
        relativeAnchorPosMs = target
        relativeAnchorTouchX = touchX
        hasLeftOrigin = hasLeftOriginThreshold(target, originMs: safeOrigin, durationMs: durationMs)
        cancelledAtOrigin = false
        lastSnapKind = .none
        lastSnapPositionMs = -1
        return ProgressScrubStartResult(targetPositionMs: target)
    }

    func update(touchX: Float, touchY: Float, containerWidthPx: Float, durationMs: Int64, config: VideoProgressScrubbingConfig, allowFineScrubbing: Bool, enterFinePx: Float, exitFinePx: Float, snapPoints: [ProgressScrubSnapPoint]) -> ProgressScrubUpdateResult {
        let upwardDragPx = dragStartY - touchY
        disabledFineAttempt = resolveFineScrubbingActive(currentlyActive: disabledFineAttempt, enabled: !config.fineScrubbingEnabled && allowFineScrubbing, upwardDragPx: upwardDragPx, enterThresholdPx: enterFinePx, exitThresholdPx: exitFinePx)
        let nextFineActive = resolveFineScrubbingActive(currentlyActive: fineActive, enabled: config.fineScrubbingEnabled && allowFineScrubbing, upwardDragPx: upwardDragPx, enterThresholdPx: enterFinePx, exitThresholdPx: exitFinePx)
        let enteredFine = nextFineActive && !fineActive
        if nextFineActive != fineActive {
            fineActive = nextFineActive
            if nextFineActive { fineAnchorPosMs = latestDragPositionMs; fineAnchorTouchX = lastTouchX }
            else { reanchoredAfterFineExit = true; relativeAnchorPosMs = latestDragPositionMs; relativeAnchorTouchX = lastTouchX }
        }
        let rawTarget: Int64
        if fineActive {
            rawTarget = resolveFineScrubPositionMs(anchorPositionMs: fineAnchorPosMs, anchorTouchX: fineAnchorTouchX, currentTouchX: touchX, containerWidthPx: containerWidthPx, durationMs: durationMs)
        } else if relativeDragActive || reanchoredAfterFineExit {
            let step = resolveRelativeScrubStep(anchorPositionMs: relativeAnchorPosMs, anchorTouchX: relativeAnchorTouchX, currentTouchX: touchX, containerWidthPx: containerWidthPx, durationMs: durationMs)
            relativeAnchorPosMs = step.nextAnchorPositionMs
            relativeAnchorTouchX = step.nextAnchorTouchX
            rawTarget = step.positionMs
        } else {
            rawTarget = resolveSeekPositionFromTouch(touchX: touchX, containerWidthPx: containerWidthPx, durationMs: durationMs)
        }
        if !hasLeftOrigin && hasLeftOriginThreshold(rawTarget, originMs: originPositionMs, durationMs: durationMs) { hasLeftOrigin = true }
        let resolution = resolveProgressScrubTarget(rawTargetPositionMs: rawTarget, originPositionMs: originPositionMs, durationMs: durationMs, hasLeftOrigin: hasLeftOrigin, fineScrubbingActive: fineActive, snapAndOriginCancelEnabled: config.snapAndOriginCancelEnabled, snapPoints: snapPoints)
        cancelledAtOrigin = resolution.cancelledAtOrigin
        let enteredNewSnap = resolution.snapKind != .none && (resolution.snapKind != lastSnapKind || resolution.positionMs != lastSnapPositionMs)
        lastSnapKind = resolution.snapKind
        lastSnapPositionMs = resolution.positionMs
        latestDragPositionMs = resolution.positionMs
        lastTouchX = touchX
        return ProgressScrubUpdateResult(targetPositionMs: resolution.positionMs, fineScrubbingActive: fineActive, enteredFineScrubbing: enteredFine, snapLabel: resolution.snapLabel, enteredNewSnap: enteredNewSnap, cancelledAtOrigin: resolution.cancelledAtOrigin)
    }

    func finish() -> Int64 { cancelledAtOrigin ? originPositionMs : latestDragPositionMs }
    func cancel() -> Int64 { originPositionMs }
    var isFineScrubbing: Bool { fineActive }
    var currentTargetPositionMs: Int64 { latestDragPositionMs }
}