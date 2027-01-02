import Foundation

/// 上游 video/ui/components/VideoControlCenterMotion.kt 的 Swift 对照：视频控制中心面板拖拽动效（位移映射进度、松手弹簧收起、密度换算、变换原点与高度约束、动效开关）。
struct VideoControlCenterMotionSpec: Equatable {
    var panelHeightPx: Float
    var dragOffsetPx: Float
    var dragProgress: Float
    var transformOrigin: String = "TOP_CENTER"
    var animatesSpring: Bool
    var dismissesOnRelease: Bool
}

func resolveVideoControlCenterMotionSpec(panelHeightPx: Float, dragOffsetPx: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> VideoControlCenterMotionSpec {
    let height = max(panelHeightPx, 1)
    let offset = max(dragOffsetPx, 0)
    let progress = min(offset / height, 1)
    return VideoControlCenterMotionSpec(panelHeightPx: height, dragOffsetPx: offset, dragProgress: progress, animatesSpring: componentMotionEnabled && !reduceMotion, dismissesOnRelease: progress >= 0.4)
}

func shouldAnimateVideoControlCenterSpring(componentMotionEnabled: Bool, reduceMotion: Bool) -> Bool { componentMotionEnabled && !reduceMotion }