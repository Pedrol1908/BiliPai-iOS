import Foundation

/// 上游 video/ui/components/SubReplyThreadRowContent.kt 的 Swift 对照：楼中楼行内容（1.5dp 连线、缩进肘部、折叠/展开子回复箭头、子孙数文案与动作点击）。
let SUB_REPLY_CONNECTOR_WIDTH_DP: Float = 1.5

struct SubReplyThreadRowContentSpec: Equatable {
    var replyId: Int64
    var indentDp: Float
    var connectorWidthDp: Float = SUB_REPLY_CONNECTOR_WIDTH_DP
    var showsParentElbow: Bool
    var showsConnectorRail: Bool
    var isExpanded: Bool
    var descendantCount: Int
    var expandToggleLabel: String
    var chevronIconName: String
}

func resolveSubReplyThreadRowContentSpec(replyId: Int64, depth: Int, maxIndent: Int, showsParentElbow: Bool, descendantCount: Int, isExpanded: Bool, indentStepDp: Float = 16) -> SubReplyThreadRowContentSpec {
    let clampedDepth = min(max(depth, 0), max(maxIndent, 0))
    let label: String
    if descendantCount <= 0 { label = "" } else { label = isExpanded ? "收起 \(descendantCount) 条回复" : "展开 \(descendantCount) 条回复" }
    return SubReplyThreadRowContentSpec(replyId: replyId, indentDp: Float(clampedDepth) * max(indentStepDp, 0), showsParentElbow: showsParentElbow, showsConnectorRail: clampedDepth > 0, isExpanded: isExpanded, descendantCount: max(descendantCount, 0), expandToggleLabel: label, chevronIconName: isExpanded ? "chevron_up" : "chevron_down")
}

func shouldShowSubReplyExpandToggle(descendantCount: Int) -> Bool { descendantCount > 0 }