import Foundation

/// 上游 dynamic/components/DynamicAuthorSearchDialog.kt 的 Swift 对照：动态作者搜索弹窗（默认空查询、输入状态随 initialQuery 重建避免恢复旧词、匹配随 users/query 重算、查询变化时列表重置、标题/关闭资源键）。
let DYNAMIC_AUTHOR_SEARCH_TITLE_RESOURCE = "w9u_dyn_author_search_title"
let DYNAMIC_AUTHOR_SEARCH_CLOSE_RESOURCE = "w9u_common_close"
let DYNAMIC_AUTHOR_SEARCH_DEFAULT_QUERY = ""

func shouldRecreateDynamicAuthorQueryStateSpec(initialQueryChanged: Bool) -> Bool {
    initialQueryChanged
}

func resolveDynamicAuthorSearchMatchesSpec(users: [String], query: String, searcher: ([String], String) -> [String]) -> [String] {
    searcher(users, query)
}

func shouldResetDynamicAuthorListStateSpec(queryChanged: Bool) -> Bool {
    queryChanged
}