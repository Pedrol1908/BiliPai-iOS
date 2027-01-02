import Foundation

/// 上游 article/ArticleContentLoadPolicy.kt 的 Swift 对照：文章/Opus 内容块评分、稀疏度回退判定与 Opus 到文章块转换。
let ARTICLE_CONTENT_SPARSE_SCORE = 800
let ARTICLE_HISTORY_REPORT_TYPE = 5

enum ArticleContentBlockModel: Equatable {
    case heading(String)
    case paragraph(String)
    case quote(String)
    case list(items: [String], ordered: Bool)
    case code(content: String, language: String)
    case mediaCard(title: String, description: String)
    case image(url: String, width: Int, height: Int)
}

struct OpusContentBlockDividerPicSpec: Equatable {
    let url: String
    let width: Int
    let height: Int
}

enum OpusContentBlockModel: Equatable {
    case text(String)
    case heading(String)
    case quote(String)
    case list(items: [String], ordered: Bool)
    case code(text: String, language: String)
    case divider(pic: OpusContentBlockDividerPicSpec?)
    case image(url: String, width: Int, height: Int)
    case linkCard(title: String, description: String)
}

func scoreArticleBlocks(_ blocks: [ArticleContentBlockModel]) -> Int {
    if blocks.isEmpty { return 0 }
    var textLength = 0
    var imageCount = 0
    var semanticScore = 0
    for block in blocks {
        switch block {
        case .heading(let text):
            textLength += text.count; semanticScore += 60
        case .paragraph(let text):
            textLength += text.count
        case .quote(let text):
            textLength += text.count; semanticScore += 40
        case .list(let items, _):
            textLength += items.reduce(0) { $0 + $1.count }
            semanticScore += 60 + items.count * 10
        case .code(let content, _):
            textLength += content.count; semanticScore += 80
        case .mediaCard(let title, let description):
            textLength += title.count + description.count; semanticScore += 200
        case .image:
            imageCount += 1
        }
    }
    return textLength + imageCount * 200 + blocks.count * 8 + semanticScore
}

func selectRicherArticleBlocks(_ candidates: [[ArticleContentBlockModel]]) -> [ArticleContentBlockModel] {
    var best: [ArticleContentBlockModel] = []
    var bestScore = -1
    for candidate in candidates {
        let score = scoreArticleBlocks(candidate)
        if score > bestScore { bestScore = score; best = candidate }
    }
    return best
}

func shouldShowArticleSummary(summary: String, blocks: [ArticleContentBlockModel]) -> Bool {
    if summary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    return !blocks.contains { block in
        switch block {
        case .heading(let text), .paragraph(let text), .quote(let text):
            return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .list(let items, _):
            return items.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        case .code(let content, _):
            return !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .mediaCard, .image:
            return false
        }
    }
}

func scoreOpusContentBlocks(_ blocks: [OpusContentBlockModel]) -> Int {
    if blocks.isEmpty { return 0 }
    var textLength = 0
    var imageCount = 0
    var semanticScore = 0
    for block in blocks {
        switch block {
        case .text(let text), .heading(let text), .quote(let text), .code(let text, _):
            textLength += text.count
            if case .heading = block { semanticScore += 60 }
            else if case .quote = block { semanticScore += 40 }
            else if case .code = block { semanticScore += 80 }
        case .list(let items, _):
            textLength += items.reduce(0) { $0 + $1.count }
            semanticScore += 60 + items.count * 10
        case .linkCard(let title, let description):
            textLength += title.count + description.count
        case .divider(let pic):
            if pic != nil { imageCount += 1 }
        case .image:
            imageCount += 1
        }
    }
    return blocks.count * 100 + imageCount * 20 + textLength + semanticScore
}

func shouldFetchArticleFallbackForOpus(opusBlocks: [OpusContentBlockModel], fallbackCvId: Int64?) -> Bool {
    if let fallbackCvId, fallbackCvId > 0 { return true }
    if opusBlocks.isEmpty { return true }
    return scoreOpusContentBlocks(opusBlocks) < ARTICLE_CONTENT_SPARSE_SCORE
}

func opusContentBlocksToArticleBlocks(_ blocks: [OpusContentBlockModel]) -> [ArticleContentBlockModel] {
    var result: [ArticleContentBlockModel] = []
    for block in blocks {
        switch block {
        case .text(let text):
            if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { result.append(.paragraph(text)) }
        case .heading(let text):
            if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { result.append(.heading(text)) }
        case .quote(let text):
            if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { result.append(.quote(text)) }
        case .list(let items, let ordered):
            result.append(.list(items: items, ordered: ordered))
        case .code(let text, let language):
            result.append(.code(content: text, language: language))
        case .divider(let pic):
            if let pic { result.append(.image(url: pic.url, width: pic.width, height: pic.height)) }
        case .image(let url, let width, let height):
            let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { result.append(.image(url: trimmed, width: width, height: height)) }
        case .linkCard(let title, let description):
            result.append(.mediaCard(title: title, description: description))
        }
    }
    return result
}