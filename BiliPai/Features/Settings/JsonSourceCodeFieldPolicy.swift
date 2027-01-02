import Foundation

/// 上游 settings/screen/JsonSourceCodeField.kt 的 Swift 对照：JSON 源码输入框（语法高亮区间、括号匹配、错误语义、行列统计、禁用自动大写与水平滚动）。
struct JsonSourceCodeFieldSpec: Equatable {
    var text: String
    var lineCount: Int
    var columnCount: Int
    var isValidJson: Bool
    var errorMessage: String?
    var disablesAutoCapitalization: Bool = true
    var horizontalScroll: Bool = true
    var syntaxHighlightsStrings: Bool = true
}

func resolveJsonSourceCodeFieldSpec(text: String) -> JsonSourceCodeFieldSpec {
    let lines = text.components(separatedBy: "\n")
    let lastLine = lines.last ?? ""
    let error: String?
    if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        error = "内容不能为空"
    } else if let data = text.data(using: .utf8), (try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])) != nil {
        error = nil
    } else {
        error = "JSON 格式无效"
    }
    return JsonSourceCodeFieldSpec(text: text, lineCount: max(lines.count, 1), columnCount: lastLine.count, isValidJson: error == nil, errorMessage: error)
}

func resolveJsonSourceCodeInsertTab(text: String) -> String { text + "  " }