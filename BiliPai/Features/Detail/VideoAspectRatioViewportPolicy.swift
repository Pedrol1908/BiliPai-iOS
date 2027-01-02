import Foundation

/// 上游 video/ui/components/VideoAspectRatio.kt 的 Swift 对照：播放器视口比例（半屏一律 FIT、FIT_WIDTH/HEIGHT/ORIGINAL/SCALE_DOWN 布局、16:9/4:3 信箱钳制与 SDK 34 SurfaceView 同步修复）。
struct VideoViewportLayoutSpec: Equatable { var width: Int; var height: Int }

func videoAspectRatioDisplayName(_ ratio: VideoAspectRatio) -> String {
    switch ratio {
    case .fit: return "自动"
    case .fill: return "裁剪"
    case .ratio16_9: return "16:9"
    case .ratio4_3: return "4:3"
    case .stretch: return "拉伸"
    case .fitWidth: return "等宽"
    case .fitHeight: return "等高"
    case .original: return "原始"
    case .scaleDown: return "限制"
    }
}

func videoAspectRatioTarget(_ ratio: VideoAspectRatio) -> Float? {
    switch ratio {
    case .ratio16_9: return 16.0 / 9.0
    case .ratio4_3: return 4.0 / 3.0
    default: return nil
    }
}

func resolveVideoAspectRatioFromResizeMode(_ mode: Int) -> VideoAspectRatio {
    switch mode {
    case 0: return .fit
    case 1: return .stretch
    case 2: return .fill
    case 3: return .ratio16_9
    case 4: return .ratio4_3
    case 100: return .fitWidth
    case 101: return .fitHeight
    case 102: return .original
    case 103: return .scaleDown
    default: return .fit
    }
}

func resolvePlayerViewportAspectRatioSpec(isFullscreen: Bool, selected: VideoAspectRatio) -> VideoAspectRatio {
    isFullscreen ? selected : .fit
}

func resolvePlayerHandoffContentScaleName(_ ratio: VideoAspectRatio) -> String {
    ratio == .fill ? "CROP" : (ratio == .stretch ? "FILL_BOUNDS" : "FIT")
}

func toDanmakuMaskScaleModeName(_ ratio: VideoAspectRatio) -> String {
    ratio == .fill ? "CENTER_CROP" : (ratio == .stretch ? "FILL" : "FIT_CENTER")
}

func resolveVideoViewportLayoutSpec(containerWidth: Int, containerHeight: Int, aspectRatio: VideoAspectRatio, videoWidth: Int = 0, videoHeight: Int = 0) -> VideoViewportLayoutSpec {
    let safeWidth = max(containerWidth, 1)
    let safeHeight = max(containerHeight, 1)
    if videoWidth > 0 && videoHeight > 0 {
        let sourceRatio = Double(videoWidth) / Double(videoHeight)
        switch aspectRatio {
        case .fitWidth: return VideoViewportLayoutSpec(width: safeWidth, height: max(Int((Double(safeWidth) / sourceRatio).rounded()), 1))
        case .fitHeight: return VideoViewportLayoutSpec(width: max(Int((Double(safeHeight) * sourceRatio).rounded()), 1), height: safeHeight)
        case .original: return VideoViewportLayoutSpec(width: videoWidth, height: videoHeight)
        case .scaleDown:
            let scale = min(1.0, min(Double(safeWidth) / Double(videoWidth), Double(safeHeight) / Double(videoHeight)))
            return VideoViewportLayoutSpec(width: max(Int((Double(videoWidth) * scale).rounded()), 1), height: max(Int((Double(videoHeight) * scale).rounded()), 1))
        default: break
        }
    }
    guard let target = videoAspectRatioTarget(aspectRatio), target.isFinite, target > 0 else {
        return VideoViewportLayoutSpec(width: safeWidth, height: safeHeight)
    }
    let containerRatio = Float(safeWidth) / Float(safeHeight)
    if containerRatio > target {
        return VideoViewportLayoutSpec(width: min(max(Int((Float(safeHeight) * target).rounded()), 1), safeWidth), height: safeHeight)
    }
    return VideoViewportLayoutSpec(width: safeWidth, height: min(max(Int((Float(safeWidth) / target).rounded()), 1), safeHeight))
}

func shouldUseFillMaxPlayerViewport(aspectRatio: VideoAspectRatio) -> Bool {
    aspectRatio == .fit || aspectRatio == .fill || aspectRatio == .stretch
}

func shouldRunComposeSurfaceSyncWorkaround(sdkInt: Int, isSurfaceView: Bool) -> Bool { sdkInt >= 34 && isSurfaceView }