import Foundation

/// 上游 search/SearchResultPageHost.kt 的 Swift 对照：搜索结果切换加载/空态/列表时保留 Pager 测量用的同一个页面根节点。
struct SearchResultPageHostState: Equatable {
    var pageIndex: Int = 0
    var contentKind: String = "loading"
    var rootNodeIdentity: Int = 0

    /// 切换内容只更新内容种类，不替换页面根节点身份。
    mutating func switchContent(_ kind: String) { contentKind = kind }
}

func resolveSearchResultPageHostIdentity(pageIndex: Int, existing: Int? = nil) -> Int {
    existing ?? pageIndex &* 31 &+ 17
}

func shouldPreserveSearchResultPageRoot(previousPageIndex: Int, nextPageIndex: Int) -> Bool {
    previousPageIndex == nextPageIndex
}