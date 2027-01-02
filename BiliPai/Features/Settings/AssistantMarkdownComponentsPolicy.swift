import Foundation

/// 上游 settings/AssistantMarkdownComponents.kt 的 Swift 对照：助手 Markdown 渲染（表格分隔行 ^:?-{3,}:?$ 对齐解析、行内标记宽度估算 ASCII 0.58/其余 1.0、水平线正则与 3 种智能 UI 围栏标签）。
let MARKDOWN_TABLE_SEPARATOR_CELL_PATTERN = "^:?-{3,}:?$"
let MARKDOWN_TABLE_INLINE_MARKUP_PATTERN = "(\\*\\*|__|~~|`)"
let MARKDOWN_HORIZONTAL_RULE_PATTERN = "^\\s*(?:---+|\\*\\*\\*+|___+)\\s*$"
let MARKDOWN_INTELLIGENT_UI_FENCE_TAGS: Set<String> = ["bili-ui", "intelligent-ui", "bilipai-ui"]

func splitMarkdownTableRow(_ line: String) -> [String]? {
    let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmed.contains("|") { return nil }
    var stripped = trimmed
    if stripped.hasPrefix("|") { stripped.removeFirst() }
    if stripped.hasSuffix("|") { stripped.removeLast() }
    let cells = stripped.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    return cells.count >= 2 ? cells : nil
}

func parseMarkdownTableAlignments(_ line: String, expectedColumns: Int) -> [String]? {
    guard let cells = splitMarkdownTableRow(line), cells.count == expectedColumns else { return nil }
    guard cells.allSatisfy({ $0.range(of: MARKDOWN_TABLE_SEPARATOR_CELL_PATTERN, options: .regularExpression) != nil }) else { return nil }
    return cells.map { cell in
        if cell.hasPrefix(":") && cell.hasSuffix(":") { return "CENTER" }
        if cell.hasSuffix(":") { return "END" }
        return "START"
    }
}

func estimateMarkdownVisualTextUnits(_ text: String) -> Float {
    let plain = text.replacingOccurrences(of: MARKDOWN_TABLE_INLINE_MARKUP_PATTERN, with: "", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
    if plain.isEmpty { return 1 }
    var units: Float = 0
    for scalar in plain.unicodeScalars {
        units += scalar.value <= 0x007F ? 0.58 : 1.0
    }
    return units
}

func isMarkdownHorizontalRule(_ line: String) -> Bool {
    line.range(of: MARKDOWN_HORIZONTAL_RULE_PATTERN, options: .regularExpression) != nil
}

func isMarkdownIntelligentUiFence(language: String) -> Bool {
    MARKDOWN_INTELLIGENT_UI_FENCE_TAGS.contains(language.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
}