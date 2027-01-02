import Foundation

/// 上游 article/ArticleCollectionNavigation.kt 的 Swift 对照：文章合集导航（8dp 间距、加载中/失败+重试/空合集/不在合集/位置与前后篇五种提示态、≥400dp 横向权重等分否则纵向堆叠）。
let ARTICLE_COLLECTION_NAVIGATION_SPACING_DP: Float = 8
let ARTICLE_COLLECTION_ROW_LAYOUT_BREAKPOINT_DP: Float = 400

func resolveArticleCollectionNeighborLayoutModeSpec(maxWidthDp: Float) -> String {
    maxWidthDp >= ARTICLE_COLLECTION_ROW_LAYOUT_BREAKPOINT_DP ? "ROW" : "COLUMN"
}

func resolveArticleCollectionNavigationStatusSpec(resultPresent: Bool, resultSuccess: Bool, position: Int?, total: Int) -> String {
    if !resultPresent { return "LOADING" }
    if !resultSuccess { return "FAILURE" }
    if position == nil { return total == 0 ? "EMPTY_COLLECTION" : "NOT_IN_COLLECTION" }
    return "NEIGHBORS"
}

func resolveArticleCollectionPositionTextSpec(position: Int, total: Int) -> String {
    "第 \(position) / \(total) 篇"
}

let ARTICLE_COLLECTION_LOADING_RESOURCE = "w15_art_loading_neighbors"
let ARTICLE_COLLECTION_ERROR_RESOURCE = "w15_art_neighbors_err"
let ARTICLE_COLLECTION_RETRY_RESOURCE = "w15_retry"
let ARTICLE_COLLECTION_EMPTY_RESOURCE = "w15_art_col_empty"
let ARTICLE_COLLECTION_NOT_IN_RESOURCE = "w15_art_not_in_col"
let ARTICLE_COLLECTION_POSITION_RESOURCE = "w15_art_pos_fmt"
let ARTICLE_COLLECTION_PREV_RESOURCE = "w15_art_prev"
let ARTICLE_COLLECTION_NEXT_RESOURCE = "w15_art_next"
let ARTICLE_COLLECTION_FIRST_RESOURCE = "w15_art_first"
let ARTICLE_COLLECTION_LAST_RESOURCE = "w15_art_last"