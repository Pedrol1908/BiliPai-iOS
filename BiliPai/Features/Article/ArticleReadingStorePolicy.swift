import Foundation

/// 上游 article/ArticleReadingStore.kt 的 Swift 对照：文章阅读存储（SharedPreferences 名 article_reading、字体 16/行距 100 默认键、每篇 position:{id} 与封顶 100 篇最近列表、集合映射 collection:{id} 与最近 100 集合、位置解析 -1/0 回退）。
let ARTICLE_READING_PREFS_NAME = "article_reading"
let ARTICLE_READING_KEY_FONT_SIZE = "font_size"
let ARTICLE_READING_KEY_LINE_SPACING = "line_spacing"
let ARTICLE_READING_KEY_RECENT_ARTICLES = "recent_articles"
let ARTICLE_READING_KEY_RECENT_COLLECTIONS = "recent_collections"
let ARTICLE_READING_DEFAULT_FONT_SIZE = 16
let ARTICLE_READING_DEFAULT_LINE_SPACING = 100
let ARTICLE_READING_MAX_RECENT = 100

struct ArticleReadingPositionSpec: Equatable {
    let blockIndex: Int
    let offset: Int
}

struct ArticleRecentUpdateSpec: Equatable {
    let ids: [Int64]
    let removedIds: [Int64]
}

func resolveArticleRecentUpdateSpec(existingCsv: String, newId: Int64, maxCount: Int = ARTICLE_READING_MAX_RECENT) -> ArticleRecentUpdateSpec {
    let parsed = existingCsv.split(separator: ",", omittingEmptySubsequences: false).compactMap { part -> Int64? in
        guard let value = Int64(part), value > 0, value != newId else { return nil }
        return value
    }
    let keepLimit = max(maxCount - 1, 0)
    let kept = Array(parsed.prefix(keepLimit))
    let removed = Array(parsed.dropFirst(keepLimit))
    return ArticleRecentUpdateSpec(ids: [newId] + kept, removedIds: removed)
}

func formatArticleReadingPositionSpec(_ position: ArticleReadingPositionSpec) -> String {
    "\(position.blockIndex):\(position.offset)"
}

func parseArticleReadingPositionSpec(_ raw: String?) -> ArticleReadingPositionSpec {
    let parts = (raw ?? "").components(separatedBy: ":")
    let rawBlock = parts.count > 0 ? Int(parts[0]) : nil
    let rawOffset = parts.count > 1 ? Int(parts[1]) : nil
    let blockIndex = rawBlock.map { max($0, -1) } ?? -1
    let offset = rawOffset.map { max($0, 0) } ?? 0
    return ArticleReadingPositionSpec(blockIndex: blockIndex, offset: offset)
}

func isValidArticlePositionSaveSpec(articleId: Int64) -> Bool {
    articleId > 0
}

func isValidArticleCollectionSaveSpec(collectionId: Int64, articleId: Int64) -> Bool {
    collectionId > 0 && articleId > 0
}

func resolveReadCollectionArticleSpec(storedValue: Int64) -> Int64? {
    storedValue > 0 ? storedValue : nil
}

func articleReadingPositionKeySpec(articleId: Int64) -> String { "position:\(articleId)" }
func articleCollectionKeySpec(collectionId: Int64) -> String { "collection:\(collectionId)" }