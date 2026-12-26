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
    func searchArticles(keyword: String, page: Int = 1) async throws -> [SearchArticle] {
        if !transport.signer.isReady { await refreshWBI() }
        let payload: SearchArticlePayload = try await transport.request("/x/web-interface/wbi/search/type", params: [
            ("search_type", "article"), ("keyword", keyword), ("page", "\(page)")
        ], wbi: true)
        return payload.result ?? []
    }
}