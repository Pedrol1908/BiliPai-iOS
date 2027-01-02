import Foundation

/// 上游 article/ArticleContentBlockParser.kt 的 Swift 对照：专栏正文块解析（标题 22sp、段落/引用/有序无序列表/代码/媒体卡/图片 7 类块、行内富文本 7 字段 span 与 #RRGGBB/#AARRGGBB/rgb() 颜色解析）。
let ARTICLE_HEADING_FONT_SIZE = 22

struct ArticleTextSpanSpec: Equatable {
    var text: String
    var fontSizeSp: Int?
    var colorArgb: Int64?
    var bold: Bool = false
    var italic: Bool = false
    var strikethrough: Bool = false
    var link: String?
}

enum ArticleContentBlockSpec: Equatable {
    case heading(text: String, spans: [ArticleTextSpanSpec] = [])
    case paragraph(text: String, spans: [ArticleTextSpanSpec] = [])
    case quote(text: String, spans: [ArticleTextSpanSpec] = [])
    case list(ordered: Bool, items: [String])
    case code(language: String, content: String)
    case mediaCard(title: String, url: String?)
    case image(url: String, width: Int, height: Int)
}

func parseArticleColor(_ raw: String?) -> Int64? {
    let value = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if value.isEmpty { return nil }
    var hex: String
    if value.hasPrefix("#") {
        hex = String(value.dropFirst())
    } else if value.lowercased().hasPrefix("rgb(") {
        let inner = value.dropFirst(4).split(separator: ")", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
        let comps = inner.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.compactMap { Int($0) }
        if comps.count < 3 { return nil }
        hex = comps.prefix(3).map { String(format: "%02x", min(max($0, 0), 255)) }.joined()
    } else {
        return nil
    }
    guard let parsed = Int64(hex, radix: 16) else { return nil }
    if hex.count == 6 { return 0xFF000000 | parsed }
    if hex.count == 8 { return parsed }
    return nil
}

func mergeAdjacentArticleListBlocks(_ blocks: [ArticleContentBlockSpec]) -> [ArticleContentBlockSpec] {
    var result: [ArticleContentBlockSpec] = []
    for block in blocks {
        if case .list(let ordered, let items) = block, case .list(let prevOrdered, let prevItems)? = result.last, prevOrdered == ordered {
            result[result.count - 1] = .list(ordered: ordered, items: prevItems + items)
        } else {
            result.append(block)
        }
    }
    return result
}