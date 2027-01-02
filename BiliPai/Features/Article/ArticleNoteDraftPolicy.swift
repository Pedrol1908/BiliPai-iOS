import Foundation

/// 上游 ArticleNoteDraftPolicy.kt 的 Swift 对照：文章摘录/提取式摘要生成视频笔记文档。
enum ArticleNoteDraftPolicy {
    static func buildArticleExcerptDocument(articleTitle: String, excerpts: [String]) -> VideoNoteEditorDocument {
        let blocks = excerpts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.map { VideoNoteEditorBlock.makeQuote(text: $0) }
        if blocks.isEmpty { return VideoNoteEditorDocument(title: articleTitle, blocks: [VideoNoteEditorBlock.makeText("")]) }
        return VideoNoteEditorDocument(title: articleTitle, blocks: blocks + [VideoNoteEditorBlock.makeText("\n")])
    }

    static func extractArticleSummarySentences(_ plainText: String, maxChars: Int = 160) -> [String] {
        let trimmed = plainText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || maxChars <= 0 { return [] }
        var sentences: [String] = []
        var current = ""
        let terminators = Set("。！？!?；;")
        for char in trimmed {
            current.append(char)
            if terminators.contains(char) {
                let sentence = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if !sentence.isEmpty { sentences.append(sentence) }
                current = ""
            }
        }
        let tail = current.trimmingCharacters(in: .whitespacesAndNewlines)
        if !tail.isEmpty { sentences.append(tail) }
        var result: [String] = []
        var total = 0
        for sentence in sentences {
            if total + sentence.count > maxChars { break }
            result.append(sentence)
            total += sentence.count
        }
        return result
    }

    static func buildArticleSummaryDraft(articleTitle: String, articlePlainText: String) -> VideoNoteEditorDocument? {
        let sentences = extractArticleSummarySentences(articlePlainText)
        if sentences.isEmpty { return nil }
        let body = sentences.map { $0 + "\n" }.joined()
        return VideoNoteEditorDocument(title: articleTitle, blocks: [
            VideoNoteEditorBlock.makeText("摘要\n", bold: true),
            VideoNoteEditorBlock.makeText(body)
        ])
    }
}