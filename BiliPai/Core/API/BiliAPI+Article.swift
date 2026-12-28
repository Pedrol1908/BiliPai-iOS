import Foundation

extension BiliAPI {
    func article(id: Int) async throws -> ArticleDetail {
        let data = try await transport.fetchData("/x/article/view", params: [("id", "\(id)")])
        let envelope = try transport.decode(ArticlePayload.self, from: data)
        guard var detail = envelope.data else { throw BiliError.decoding("专栏内容为空") }
        // 合集信息在 viewinfo 接口的 data.list 中；取不到不影响正文阅读
        if detail.list == nil,
           let infoData = try? await transport.fetchData("/x/article/viewinfo", params: [("id", "\(id)")]),
           let info = try? transport.decode(ArticleInfoPayload.self, from: infoData) {
            detail.list = info.data?.list
        }
        return detail
    }
}

struct SearchArticle: Codable {
    let id: FlexibleInt?
    let title: String?
    let desc: String?
    let author: String?
    let view: FlexibleInt?
}

private struct SearchArticlePayload: Codable { let result: [SearchArticle]? }

extension BiliAPI {
    /// 专栏点赞 / 取消点赞（上游 likeArticle，type 1=点赞 3=取消）
    func setArticleLike(id: Int, like: Bool) async throws -> EmptyPayload {
        try await transport.postForm("/x/article/like", params: [
            ("id", "\(id)"), ("type", like ? "1" : "3"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 专栏收藏 / 取消收藏（上游 addFavorite / removeFavorite）
    func setArticleFavorite(id: Int, favorite: Bool) async throws -> EmptyPayload {
        let path = favorite ? "/x/article/favorites/add" : "/x/article/favorites/del"
        return try await transport.postForm(path, params: [
            ("id", "\(id)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    func searchArticles(
        keyword: String,
        page: Int = 1,
        order: String = "totalrank",
        categoryId: Int = 0
    ) async throws -> [SearchArticle] {
        if !transport.signer.isReady { await refreshWBI() }
        var params: [(String, String)] = [
            ("search_type", "article"),
            ("keyword", keyword),
            ("page", "\(page)"),
        ]
        if order != "totalrank" { params.append(("order", order)) }
        params.append(("category_id", "\(categoryId)"))
        params.append(contentsOf: [("page_size", "20"), ("platform", "pc"), ("web_location", "1430654")])
        let payload: SearchArticlePayload = try await transport.request("/x/web-interface/wbi/search/type", params: params, wbi: true)
        return payload.result ?? []
    }
}