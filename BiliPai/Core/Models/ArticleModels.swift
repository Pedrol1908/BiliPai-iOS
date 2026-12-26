import Foundation

struct ArticleAuthor: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
}

struct ArticleDetail: Codable {
    let id: FlexibleInt?
    let title: String?
    let summary: String?
    let content: String?
    let pub_time: FlexibleInt?
    let author: ArticleAuthor?
}

struct ArticlePayload: Codable {
    let data: ArticleDetail?
}

enum HTMLText {
    static func plain(_ html: String) -> String {
        var text = html
            .replacingOccurrences(of: "<br\s*/?>", with: "\n", options: .regularExpression)
            .replacingOccurrences(of: "</p>", with: "\n\n")
        text = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        for (entity, value) in [("&nbsp;", " "), ("&amp;", "&"), ("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\"")] {
            text = text.replacingOccurrences(of: entity, with: value)
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}