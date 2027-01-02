import Foundation

/// 上游 video/ui/components/SubReplyThreadRows.kt 的 Swift 对照：楼中楼线程缩进与连线（宽度 ≥840/680/520 对应 5/4/3 层，否则 2 层；最大跟踪深度 30；回复前缀识别）。
let MAX_SUB_REPLY_THREAD_INDENT = 2
let MAX_TRACKED_SUB_REPLY_RAIL_DEPTH = 30

func resolveMaxSubReplyThreadIndent(availableWidthDp: Float) -> Int {
    if availableWidthDp >= 840 { return 5 }
    if availableWidthDp >= 680 { return 4 }
    if availableWidthDp >= 520 { return 3 }
    return MAX_SUB_REPLY_THREAD_INDENT
}

func hasThreadReplyPrefix(message: String, parentName: String) -> Bool {
    let text = message.drop(while: { $0 == " " || $0 == "\t" || $0 == "\n" })
    guard text.hasPrefix("回复") || text.hasPrefix("回覆") else { return false }
    let mention = text.dropFirst(2).drop(while: { $0 == " " || $0 == "\t" })
    guard mention.hasPrefix("@\(parentName)") else { return false }
    let rest = mention.dropFirst(parentName.count + 1).drop(while: { $0 == " " || $0 == "\t" })
    guard let separator = rest.first else { return false }
    return separator == ":" || separator == "："
}

struct SubReplyThreadRowSpec: Equatable {
    var replyId: Int64
    var depth: Int
    var maxIndent: Int
    var showsParentElbow: Bool
    var hasNextSibling: Bool
    var parentUnavailable: Bool
}

func resolveSubReplyThreadRowSpec(replyId: Int64, parentId: Int64, parentUnavailable: Bool, depth: Int, maxIndent: Int, hasNextSibling: Bool) -> SubReplyThreadRowSpec {
    let clampedDepth = min(max(depth, 0), min(maxIndent, MAX_TRACKED_SUB_REPLY_RAIL_DEPTH))
    return SubReplyThreadRowSpec(replyId: replyId, depth: clampedDepth, maxIndent: maxIndent, showsParentElbow: clampedDepth < maxIndent && !parentUnavailable && parentId != 0, hasNextSibling: hasNextSibling, parentUnavailable: parentUnavailable)
}