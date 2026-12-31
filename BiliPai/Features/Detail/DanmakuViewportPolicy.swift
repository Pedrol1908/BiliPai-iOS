import Foundation

/// 上游 DanmakuViewportPolicy.kt 的 Swift 对照：弹幕视口有效性与竖屏上方留白带计算。
struct DanmakuViewport: Equatable { let widthPx: Int; let heightPx: Int; let density: Float; var fillDisplayArea: Bool = false }
struct PortraitDanmakuUpperRegion: Equatable { let topPx: Int; let heightPx: Int }

enum DanmakuViewportPolicy {
    static func resolveDanmakuViewport(widthPx: Int, heightPx: Int, density: Float, fillDisplayArea: Bool = false) -> DanmakuViewport? {
        if widthPx <= 0 || heightPx <= 0 || !density.isFinite || density <= 0 { return nil }
        return DanmakuViewport(widthPx: widthPx, heightPx: heightPx, density: density, fillDisplayArea: fillDisplayArea)
    }

    static func resolvePortraitDanmakuUpperRegion(containerWidthPx: Int, containerHeightPx: Int, videoViewportWidthPx: Int, videoViewportHeightPx: Int, videoWidth: Int, videoHeight: Int, fitVideoInsideViewport: Bool, viewportOffsetYPx: Float, safeTopPx: Int, minimumHeightPx: Float, videoScale: Float = 1, videoTranslationYPx: Float = 0) -> PortraitDanmakuUpperRegion? {
        if containerWidthPx <= 0 || containerHeightPx <= containerWidthPx || videoViewportWidthPx <= 0 || videoViewportHeightPx <= 0 || videoWidth <= videoHeight || videoHeight <= 0 || !videoScale.isFinite || videoScale <= 0 || !viewportOffsetYPx.isFinite || !videoTranslationYPx.isFinite || !minimumHeightPx.isFinite || minimumHeightPx <= 0 { return nil }
        let pictureHeight: Float
        if fitVideoInsideViewport { pictureHeight = min(Float(videoViewportHeightPx), Float(videoViewportWidthPx) * (Float(videoHeight) / Float(videoWidth))) }
        else { pictureHeight = Float(videoViewportHeightPx) }
        let pictureTop = Float(containerHeightPx - videoViewportHeightPx) / 2 + viewportOffsetYPx + (Float(videoViewportHeightPx) - pictureHeight * videoScale) / 2 + videoTranslationYPx
        let top = max(safeTopPx, 0)
        let bottom = min(max(Int(floor(pictureTop)), 0), containerHeightPx)
        let height = bottom - top
        if Float(height) < minimumHeightPx { return nil }
        return PortraitDanmakuUpperRegion(topPx: top, heightPx: height)
    }
}