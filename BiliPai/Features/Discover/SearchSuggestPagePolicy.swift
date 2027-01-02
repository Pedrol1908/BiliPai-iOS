import Foundation

/// 上游 search/SearchSuggestPage.kt 的 Swift 对照：搜索建议页（关键词/UP/PGC 三种行类型、徽标字段与 #RRGGBB / #AARRGGBB 颜色解析）。
enum SearchSuggestRowKindSpec: String, Equatable, CaseIterable { case keyword = "KEYWORD", up = "UP", pgc = "PGC" }

struct SearchSuggestRowSpec: Equatable {
    var kind: SearchSuggestRowKindSpec
    var text: String
    var badgeText: String?
    var coverUrl: String?
    var highlightKeyword: String?
}

func parseSearchSuggestHexColor(_ raw: String) -> UInt32? {
    var hex = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if hex.hasPrefix("#") { hex.removeFirst() }
    guard hex.count == 6 || hex.count == 8, let value = UInt32(hex, radix: 16) else { return nil }
    return hex.count == 6 ? (value | 0xFF000000) : value
}

func resolveSearchSuggestRowSpec(kind: SearchSuggestRowKindSpec, text: String, badgeText: String?, coverUrl: String?, query: String) -> SearchSuggestRowSpec {
    let trimmedBadge = badgeText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let trimmedCover = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return SearchSuggestRowSpec(kind: kind, text: text, badgeText: trimmedBadge.isEmpty ? nil : trimmedBadge, coverUrl: trimmedCover.isEmpty ? nil : trimmedCover, highlightKeyword: q.isEmpty ? nil : q)
}