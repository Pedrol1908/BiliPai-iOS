import Foundation

/// 上游 plugin/bpx/BpxSourceAuditSheet.kt 的 Swift 对照：BPX 源码审计面板（源码行展示、行号高亮、复制源码、横向滚动与长行裁剪）。
struct BpxSourceAuditSheetSpec: Equatable {
    var scriptId: String
    var sourceText: String
    var highlightedLine: Int?
    var lineCount: Int
    var canCopy: Bool
    var horizontalScrollable: Bool = true
    var maxVisibleLines: Int = 200
    var sourceHash: String
}

func resolveBpxSourceAuditSheetSpec(scriptId: String, sourceText: String, highlightedLine: Int?, sourceHash: String) -> BpxSourceAuditSheetSpec {
    let lines = sourceText.isEmpty ? 0 : sourceText.components(separatedBy: "\n").count
    let validLine = highlightedLine.flatMap { $0 >= 1 && $0 <= lines ? $0 : nil }
    return BpxSourceAuditSheetSpec(scriptId: scriptId, sourceText: sourceText, highlightedLine: validLine, lineCount: lines, canCopy: !sourceText.isEmpty, sourceHash: sourceHash)
}

func resolveBpxSourceAuditVisibleLineRange(scrollLine: Int, maxVisibleLines: Int, totalLines: Int) -> (start: Int, end: Int) {
    let start = min(max(scrollLine, 1), max(totalLines, 1))
    let end = min(start + max(maxVisibleLines, 1) - 1, max(totalLines, 1))
    return (start, end)
}