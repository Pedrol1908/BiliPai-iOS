import Foundation

/// 上游 video/ui/components/DanmakuToolbarBubbleShape.kt 的 Swift 对照：弹幕工具气泡箭头方向/圆角/半底宽与 X 坐标钳制。
struct DanmakuBubbleAnchor: Equatable {
    var tapX: Float
    var top: Float
    var bottom: Float
}

struct DanmakuBubblePathSpec: Equatable {
    var pointsUp: Bool
    var arrowPx: Float
    var top: Float
    var bottom: Float
    var radius: Float
    var halfBase: Float
    var anchorX: Float
    var tipY: Float
}

func resolveDanmakuToolbarBubblePathSpec(anchor: DanmakuBubbleAnchor, bubbleX: Float, bubbleY: Float, width: Float, height: Float, density: Float, gap: Float = 0) -> DanmakuBubblePathSpec {
    _ = gap
    let pointsUp = bubbleY + height * 0.5 >= (anchor.top + anchor.bottom) * 0.5
    let arrow = min(6 * max(density, 1), height / 4)
    let top = pointsUp ? arrow : 0
    let bottom = pointsUp ? height : height - arrow
    let radius = min((bottom - top) / 2, width / 4)
    let halfBase = min(arrow * 2 / 3, width / 8)
    let rawX = anchor.tapX - bubbleX
    let minX = radius + halfBase
    let maxX = max(width - radius - halfBase, minX)
    let anchorX = min(max(rawX, minX), maxX)
    let tipY = pointsUp ? 0 : height
    return DanmakuBubblePathSpec(pointsUp: pointsUp, arrowPx: arrow, top: top, bottom: bottom, radius: radius, halfBase: halfBase, anchorX: anchorX, tipY: tipY)
}