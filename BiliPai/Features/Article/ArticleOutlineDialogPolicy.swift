import Foundation

/// 上游 article/ArticleOutlineDialog.kt 的 Swift 对照：文章目录弹层（高度 = clamp(屏高-200, 48, 420)dp、初始项按当前 blockIndex 下标或 0、空态/标题资源键）。
struct ArticleOutlineEntrySpec: Equatable {
    let blockIndex: Int
    let title: String
}

func resolveArticleOutlineMaxHeightDpSpec(screenHeightDp: Int) -> Int {
    let raw = screenHeightDp - 200
    return min(max(raw, 48), 420)
}

func resolveArticleOutlineInitialIndexSpec(entries: [ArticleOutlineEntrySpec], currentBlock: Int?) -> Int {
    guard let currentBlock = currentBlock else { return 0 }
    guard let index = entries.firstIndex(where: { $0.blockIndex == currentBlock }) else { return 0 }
    return max(index, 0)
}

let ARTICLE_OUTLINE_TITLE_RESOURCE = "w15_art_toc"
let ARTICLE_OUTLINE_EMPTY_RESOURCE = "w15_art_no_toc"