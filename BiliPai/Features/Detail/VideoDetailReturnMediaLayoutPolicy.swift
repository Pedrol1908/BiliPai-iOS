import Foundation

/// 上游 video/screen/VideoDetailReturnMediaLayout.kt 的 Swift 对照：详情返回媒体布局（卡片顶内边距 = (morphDepth-0.9)/0.1 钳制 0..1、堆叠信息顶 = mediaFrame 底 + 间距/逆缩放、槽位交接平移与播放器 cover 变换）。
func resolveVideoDetailCardTopInsetFractionSpec(morphDepth: Float) -> Float {
    min(max((morphDepth - 0.9) / 0.1, 0), 1)
}

struct VideoDetailReturnMediaFrameSpec: Equatable {
    var offsetXPx: Int
    var offsetYPx: Int
    var widthPx: Int
    var heightPx: Int
}

func resolveVideoDetailStackedInfoTopPxSpec(infoAnchorYInViewportPx: Int, sourceScale: Float, coverOffsetYPx: Int, coverHeightPx: Int, inverseScaleY: Float, mediaFrame: VideoDetailReturnMediaFrameSpec?) -> Int {
    let infoTop = Float(infoAnchorYInViewportPx) * sourceScale
    guard let frame = mediaFrame else { return Int((infoTop * inverseScaleY).rounded()) }
    let gap = infoTop - Float(coverOffsetYPx + coverHeightPx)
    return frame.offsetYPx + frame.heightPx + Int((gap * inverseScaleY).rounded())
}

func resolveVideoDetailReturnMediaFrameInSlotSpec(frame: VideoDetailReturnMediaFrameSpec, slotOriginX: Float, slotOriginY: Float, handoffProgress: Float) -> VideoDetailReturnMediaFrameSpec {
    let progress = min(max(handoffProgress, 0), 1)
    if slotOriginX == 0 && slotOriginY == 0 || progress == 0 { return frame }
    var next = frame
    next.offsetXPx = Int((Float(frame.offsetXPx) - slotOriginX * progress).rounded())
    next.offsetYPx = Int((Float(frame.offsetYPx) - slotOriginY * progress).rounded())
    return next
}

struct VideoDetailReturnPlayerTransformSpec: Equatable { var translationXPx: Float; var translationYPx: Float; var scale: Float }

func resolveVideoDetailReturnPlayerTransformSpec(contentWidthPx: Int, contentHeightPx: Int, frame: VideoDetailReturnMediaFrameSpec) -> VideoDetailReturnPlayerTransformSpec {
    let width = Float(max(contentWidthPx, 1))
    let height = Float(max(contentHeightPx, 1))
    let scale = max(Float(frame.widthPx) / width, Float(frame.heightPx) / height)
    return VideoDetailReturnPlayerTransformSpec(translationXPx: Float(frame.offsetXPx) + (Float(frame.widthPx) - width * scale) / 2, translationYPx: Float(frame.offsetYPx) + (Float(frame.heightPx) - height * scale) / 2, scale: scale)
}