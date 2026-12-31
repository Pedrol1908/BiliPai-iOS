import Foundation

/// 上游 ArticleOutlinePolicy.kt 的 Swift 对照：专栏标题目录构建与当前块定位。
struct ArticleOutlineEntry: Equatable {
    let blockIndex: Int
    let title: String
}

struct ArticleOutlineBlock: Equatable {
    let blockIndex: Int
    let headingText: String?
    let spans: [String]
}

enum ArticleOutlinePolicy {
    static func buildArticleOutline(blocks: [ArticleOutlineBlock]) -> [ArticleOutlineEntry] {
        blocks.compactMap { block in
            guard let headingText = block.headingText else { return nil }
            let raw = headingText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? block.spans.joined() : headingText
            let title = raw.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
            return title.isEmpty ? nil : ArticleOutlineEntry(blockIndex: block.blockIndex, title: title)
        }
    }

    static func resolveCurrentBlock(entries: [ArticleOutlineEntry], bodyBlockIndex: Int, blockCount: Int) -> Int? {
        guard bodyBlockIndex >= 0, bodyBlockIndex < blockCount else { return nil }
        return entries.last(where: { $0.blockIndex <= bodyBlockIndex })?.blockIndex
    }

    static func resolveListIndex(entry: ArticleOutlineEntry, headerCount: Int, blockCount: Int) -> Int? {
        guard entry.blockIndex >= 0, entry.blockIndex < blockCount else { return nil }
        return headerCount + entry.blockIndex
    }
}