import Foundation

/// 上游 ArticleReadingPolicy.kt 的 Swift 对照：专栏字号/行距预设与阅读位置换算。
struct ArticleReadingPreferences: Equatable {
    var fontSizeSp: Int = 16
    var lineSpacingPercent: Int = 100
    var fontScale: Float { Float(fontSizeSp) / 16 }
    var lineScale: Float { Float(lineSpacingPercent) / 100 }
}

let articleFontSizePresets = [14, 16, 18, 20]
let articleLineSpacingPresets = [100, 115, 130]

struct ArticleReadingPosition: Equatable {
    var blockIndex: Int = -1
    var offset: Int = 0
}

enum ArticleReadingPolicy {
    static func normalizeArticleReadingPreferences(fontSize: Int, lineSpacing: Int) -> ArticleReadingPreferences {
        ArticleReadingPreferences(
            fontSizeSp: articleFontSizePresets.contains(fontSize) ? fontSize : 16,
            lineSpacingPercent: articleLineSpacingPresets.contains(lineSpacing) ? lineSpacing : 100
        )
    }

    static func resolveArticleReadingListPosition(position: ArticleReadingPosition, headerCount: Int, blockCount: Int) -> (Int, Int) {
        if position.blockIndex < 0 || blockCount <= 0 { return (0, 0) }
        let block = min(position.blockIndex, blockCount - 1)
        let offset = block == position.blockIndex ? max(0, position.offset) : 0
        return (headerCount + block, offset)
    }

    static func captureArticleReadingPosition(listIndex: Int, offset: Int, headerCount: Int, blockCount: Int) -> ArticleReadingPosition? {
        if listIndex < headerCount { return ArticleReadingPosition() }
        if listIndex >= headerCount + blockCount { return nil }
        return ArticleReadingPosition(blockIndex: listIndex - headerCount, offset: max(0, offset))
    }
}