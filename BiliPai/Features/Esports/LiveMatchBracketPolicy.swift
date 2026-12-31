import Foundation

/// 上游 LiveMatchBracketPolicy.kt 的 Swift 对照：赛事淘汰赛括号布局与评分标签。
final class LiveMatchBracketNode {
    let children: [LiveMatchBracketNode]
    init(children: [LiveMatchBracketNode] = []) { self.children = children }
}
struct LiveBracketPlacement: Equatable { let node: Int; let column: Int; let row: Float; let key: String }
struct LiveBracketEdge: Equatable { let child: Int; let parent: Int }
struct LiveBracketLayout: Equatable { let nodes: [LiveBracketPlacement]; let edges: [LiveBracketEdge]; let columns: Int; let rows: Int; let truncated: Bool }

enum LiveMatchBracketPolicy {
    static func liveMatchBracketLayout(roots: [LiveMatchBracketNode]) -> LiveBracketLayout {
        var nodes: [LiveBracketPlacement] = []
        var edges: [LiveBracketEdge] = []
        var nextLeaf = 0
        var maxDepth = 0
        var truncated = false
        func visit(_ node: LiveMatchBracketNode, depth: Int, key: String) -> Int? {
            if nodes.count >= 64 || depth > 8 { truncated = true; return nil }
            let index = nodes.count
            maxDepth = max(maxDepth, depth)
            nodes.append(LiveBracketPlacement(node: index, column: depth, row: 0, key: key))
            let children = node.children.enumerated().compactMap { childIndex, child in
                visit(child, depth: depth + 1, key: "\(key).\(childIndex)")
            }
            let row: Float
            if children.isEmpty { row = Float(nextLeaf); nextLeaf += 1 }
            else { row = Float(children.map { nodes[$0].row }.reduce(0, +)) / Float(children.count) }
            nodes[index] = LiveBracketPlacement(node: index, column: depth, row: row, key: key)
            for child in children { edges.append(LiveBracketEdge(child: child, parent: index)) }
            return index
        }
        for (index, root) in roots.enumerated() { _ = visit(root, depth: 0, key: String(index)) }
        let placed = nodes.map { LiveBracketPlacement(node: $0.node, column: maxDepth - $0.column, row: $0.row, key: $0.key) }
        return LiveBracketLayout(nodes: placed, edges: edges, columns: nodes.isEmpty ? 0 : maxDepth + 1, rows: nextLeaf, truncated: truncated)
    }

    static func liveMatchGradeLabel(average: String?, users: Int64?) -> String {
        if users == 0 { return "暂无评分" }
        guard let average, let value = Float(average), value.isFinite, value >= 0, value <= 10 else { return "—" }
        return String(format: "%.1f", value)
    }
}