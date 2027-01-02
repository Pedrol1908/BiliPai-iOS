import Foundation

/// 上游 settings/ui/AboutDevelopersHoneycomb.kt 的 Swift 对照：开发者蜂巢网格（卡片缩放 0.72..1.65/全屏 0.78..1.80、√3/2 行高 0.8660254、中心 1.22/边缘 0.55/拉入 0.26/间距 1.30、6 方向轴向环与部分环选取）。
let HONEYCOMB_CARD_MIN_ZOOM: Float = 0.72
let HONEYCOMB_CARD_MAX_ZOOM: Float = 1.65
let HONEYCOMB_FULLSCREEN_MIN_ZOOM: Float = 0.78
let HONEYCOMB_FULLSCREEN_MAX_ZOOM: Float = 1.80
let HEX_ROW_Y_RATIO: Float = 0.8660254
let HONEYCOMB_CENTER_BOOST_SCALE: Float = 1.22
let HONEYCOMB_EDGE_FLOOR_SCALE: Float = 0.55
let HONEYCOMB_PULL_IN_STRENGTH: Float = 0.26
let HONEYCOMB_PITCH_RATIO: Float = 1.30
let HONEYCOMB_AVATAR_SIZE_HINT_DP: Float = 76
let HONEYCOMB_CURVE_FALLOFF: Float = 0.64
let HONEYCOMB_EDGE_FADE_START: Float = 2.75
let HONEYCOMB_EDGE_FADE_END: Float = 4.25
let HONEYCOMB_CLICK_GUARD_MS: Int64 = 80
let HONEYCOMB_FLING_FRICTION: Float = 1.65
let HEX_SPIRAL_DIRECTIONS: [(q: Int, r: Int)] = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)]

func axialToUnitOffsetSpec(q: Int, r: Int) -> (x: Float, y: Float) {
    (x: Float(q) + Float(r) * 0.5, y: Float(r) * HEX_ROW_Y_RATIO)
}

func buildHexRingAxialsSpec(ring: Int) -> [(q: Int, r: Int)] {
    if ring <= 0 { return [(0, 0)] }
    var result: [(q: Int, r: Int)] = []
    var q = 0
    var r = -ring
    for direction in HEX_SPIRAL_DIRECTIONS {
        for _ in 0..<ring {
            result.append((q, r))
            q += direction.q
            r += direction.r
        }
    }
    return result
}

func buildHoneycombRingAssignmentSpec(developerCount: Int) -> [(ring: Int, q: Int, r: Int)] {
    if developerCount <= 0 { return [] }
    var nodes: [(ring: Int, q: Int, r: Int)] = [(0, 0, 0)]
    var index = 1
    var ring = 1
    while index < developerCount {
        let ringSlots = buildHexRingAxialsSpec(ring: ring)
        let remaining = developerCount - index
        let slots = remaining >= ringSlots.count ? ringSlots : Array(ringSlots.prefix(remaining))
        for coord in slots {
            nodes.append((ring, coord.q, coord.r))
            index += 1
        }
        ring += 1
    }
    return nodes
}

func clampHoneycombZoomSpec(zoom: Float, fullscreen: Bool) -> Float {
    fullscreen ? min(max(zoom, HONEYCOMB_FULLSCREEN_MIN_ZOOM), HONEYCOMB_FULLSCREEN_MAX_ZOOM) : min(max(zoom, HONEYCOMB_CARD_MIN_ZOOM), HONEYCOMB_CARD_MAX_ZOOM)
}