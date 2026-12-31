import Foundation

extension BiliAPI {
    /// UP主空间专栏列表（上游 getSpaceArticleList / x/space/wbi/article，wbi 签名）
    func spaceArticles(mid: Int, page: Int = 1, pageSize: Int = 30) async throws -> SpaceArticlePage {
        let response: SpaceArticleResponse = try await transport.request("/x/space/wbi/article", params: [
            ("mid", "\(mid)"), ("pn", "\(page)"), ("ps", "\(pageSize)"), ("sort", "publish_time")
        ], wbi: true)
        let data = response.data
        let items = data?.list ?? []
        let total = data?.totalCount ?? 0
        let hasMore = data?.hasMore ?? (page * pageSize < total)
        return SpaceArticlePage(items: items, hasMore: hasMore, total: total)
    }
}
