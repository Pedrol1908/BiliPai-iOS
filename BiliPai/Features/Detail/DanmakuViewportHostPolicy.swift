import Foundation

/// 上游 video/ui/section/DanmakuViewportHost.kt 的 Swift 对照：弹幕视口宿主（平板弹幕样式由详情布局注入而非设备方向决定、默认 false；视口按约束尺寸 + 系统密度 + fillDisplayArea 计算并按本机密度转 dp）。
struct DanmakuViewportHostParamsSpec: Equatable {
    let maxWidthPx: Int
    let maxHeightPx: Int
    let systemDensity: Float
    let fillDisplayArea: Bool
}

func resolveDanmakuViewportHostParamsSpec(maxWidthPx: Int, maxHeightPx: Int, systemDensity: Float, fillDisplayArea: Bool = false) -> DanmakuViewportHostParamsSpec {
    DanmakuViewportHostParamsSpec(maxWidthPx: maxWidthPx, maxHeightPx: maxHeightPx, systemDensity: systemDensity, fillDisplayArea: fillDisplayArea)
}

func resolveDanmakuViewportSizeDpSpec(viewportWidthPx: Int, viewportHeightPx: Int, localDensity: Float) -> (widthDp: Float, heightDp: Float) {
    let safeDensity = max(localDensity, 0.01)
    return (Float(viewportWidthPx) / safeDensity, Float(viewportHeightPx) / safeDensity)
}

func shouldRenderDanmakuViewportHostSpec(hasResolvedViewport: Bool) -> Bool {
    hasResolvedViewport
}