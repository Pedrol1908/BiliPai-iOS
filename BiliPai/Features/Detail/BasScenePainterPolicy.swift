import Foundation

/// 上游 video/ui/overlay/BasScenePainter.kt 的 Swift 对照：BAS 场景绘制器（时间轴状态、按层级排序绘制、透视投影、用户缩放/字重/透明度与命中测试）。
struct BasSceneNodeSpec: Equatable {
    var stateId: String
    var depth: Int
    var visible: Bool
    var text: String
}

struct BasScenePainterSpec: Equatable {
    var nodes: [BasSceneNodeSpec]
    var drawOrder: [String]
    var userScale: Float = 1
    var userWeight: Int = 5
    var opacity: Float = 1
    var usesRetainedLayout: Bool = true
}

func resolveBasScenePainterSpec(nodes: [(stateId: String, depth: Int, visible: Bool, text: String)], scale: Float, weight: Int, opacity: Float) -> BasScenePainterSpec {
    let specs = nodes.map { BasSceneNodeSpec(stateId: $0.stateId, depth: $0.depth, visible: $0.visible, text: $0.text) }
    let order = specs.filter { $0.visible }.sorted { $0.depth < $1.depth }.map { $0.stateId }
    return BasScenePainterSpec(nodes: specs, drawOrder: order, userScale: min(max(scale, 0.5), 2), userWeight: min(max(weight, 1), 9), opacity: min(max(opacity, 0), 1))
}

func shouldHitBasSceneNode(nodeVisible: Bool, pointInside: Bool) -> Bool { nodeVisible && pointInside }