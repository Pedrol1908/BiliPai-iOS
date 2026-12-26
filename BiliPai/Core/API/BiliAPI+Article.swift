import Foundation

extension BiliAPI {
    func article(id: Int) async throws -> ArticleDetail {
        let data = try await transport.fetchData("/x/article/view", params: [("id", "\(id)")])
        let envelope = try transport.decode(ArticlePayload.self, from: data)
        guard let detail = envelope.data else { throw BiliError.decoding("专栏内容为空") }
        return detail
    }
}