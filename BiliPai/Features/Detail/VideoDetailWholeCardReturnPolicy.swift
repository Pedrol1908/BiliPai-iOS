import Foundation

/// 上游 video/screen/VideoDetailWholeCardReturn.kt 的 Swift 对照：整卡返回像素快照几何兼容判定与交接透明度。
let MAX_WHOLE_CARD_HEIGHT_ERROR_PX: Float = 1

struct VideoCardReturnBounds: Equatable {
    let width: Float
    let height: Float
}

/// 整卡像素按等比宽度绘制；窗口缩放或列数重排导致长宽比偏移时跳过旧快照，避免裁字或露底。
func isWholeCardReturnSnapshotGeometryCompatible(bitmapWidth: Int, bitmapHeight: Int, sourceBounds: VideoCardReturnBounds?) -> Bool {
    if bitmapWidth <= 1 || bitmapHeight <= 1 { return false }
    guard let bounds = sourceBounds, bounds.width > 1, bounds.height > 1 else { return false }
    let drawnHeight = Float(bitmapHeight) * (bounds.width / Float(bitmapWidth))
    return abs(drawnHeight - bounds.height) <= MAX_WHOLE_CARD_HEIGHT_ERROR_PX
}

/// 整卡交接透明度：提交后空闲为 1，非返回中为 0，其余按深度过渡。
func resolveVideoCardWholeCardReturnHandoffAlpha(_ depth: Float) -> Float {
    min(max(depth, 0), 1)
}

func resolveVideoDetailWholeCardReturnAlpha(depth: Float, returning: Bool, committedIdle: Bool) -> Float {
    if committedIdle { return 1 }
    if !returning { return 0 }
    return resolveVideoCardWholeCardReturnHandoffAlpha(depth)
}

/// 实际图层透明度：保留后台预览内容或未提交返回时为 0，否则按手势/阶段判定 committedIdle。
func resolveVideoDetailWholeCardReturnLayerAlpha(depth: Float, committedReturn: Bool, gestureInProgress: Bool, phase: VideoCardTransitionBackgroundPhase, keepLoadedContentForBackPreview: Bool) -> Float {
    if keepLoadedContentForBackPreview || !committedReturn { return 0 }
    return resolveVideoDetailWholeCardReturnAlpha(depth: depth, returning: true, committedIdle: committedReturn && !gestureInProgress && phase == .idle)
}