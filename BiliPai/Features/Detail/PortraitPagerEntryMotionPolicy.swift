import Foundation

/// 上游 video/screen/PortraitPagerEntryMotion.kt 的 Swift 对照：竖屏分页入场运动（起点取进入前窗口坐标、系统栏变化不重定位；按进度在源矩形与视口目标矩形间插值）。
struct PortraitPagerEntryRect: Equatable {
    var x: Float
    var y: Float
    var width: Float
    var height: Float
}

func resolvePortraitPagerEntryBounds(sourceInWindow: PortraitPagerEntryRect?, viewportOriginX: Float, viewportOriginY: Float, viewportWidth: Float, viewportHeight: Float, progress: Float) -> PortraitPagerEntryRect {
    let target = PortraitPagerEntryRect(x: 0, y: 0, width: max(viewportWidth, 0), height: max(viewportHeight, 0))
    guard let source = sourceInWindow else { return target }
    let p = min(max(progress, 0), 1)
    let sx = source.x - viewportOriginX
    let sy = source.y - viewportOriginY
    return PortraitPagerEntryRect(x: sx + (target.x - sx) * p, y: sy + (target.y - sy) * p, width: source.width + (target.width - source.width) * p, height: source.height + (target.height - source.height) * p)
}

func shouldPlayPortraitPagerEntryMotion(componentMotionEnabled: Bool, reduceMotion: Bool, lifecycleResumed: Bool) -> Bool {
    componentMotionEnabled && !reduceMotion && lifecycleResumed
}

func shouldRecapturePortraitPagerEntrySourceAfterSystemBarChange() -> Bool { false }