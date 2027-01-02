import Foundation

/// 上游 search/SearchResultContainerTransition.kt 的 Swift 对照：搜索结果卡片共享容器键与可恢复目标（UP/Bangumi/专栏/动态），序列化字段顺序固定。
enum SearchCardKind: String, CaseIterable, Equatable {
    case up = "UP", bangumi = "BANGUMI", article = "ARTICLE", dynamic = "DYNAMIC"
}

struct SearchCardTarget: Equatable {
    var kind: SearchCardKind
    var id: Int64
    var sourceKey: String
    var title: String = ""
    var dynamicId: String = ""
}

func searchUpContainerKey(_ mid: Int64) -> String { "search-up-container:\(mid)" }
func searchBangumiContainerKey(_ seasonId: Int64) -> String { "search-bangumi-container:\(seasonId)" }
func searchArticleContainerKey(_ articleId: Int64) -> String { "search-article-container:\(articleId)" }

func saveSearchCardTarget(_ target: SearchCardTarget) -> [String] {
    [target.kind.rawValue, String(target.id), target.sourceKey, target.title, target.dynamicId]
}

func restoreSearchCardTarget(_ values: [String]) -> SearchCardTarget? {
    guard values.count >= 3, let kind = SearchCardKind(rawValue: values[0]), let id = Int64(values[1]) else { return nil }
    return SearchCardTarget(kind: kind, id: id, sourceKey: values[2], title: values.count > 3 ? values[3] : "", dynamicId: values.count > 4 ? values[4] : "")
}