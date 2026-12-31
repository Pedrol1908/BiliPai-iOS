import Foundation

extension BiliAPI {
    /// UP主空间课堂课程（上游 getSpaceCheese / pugv/app/web/season/page）
    func spaceCheese(mid: Int, page: Int = 1, pageSize: Int = 30) async throws -> SpaceCheesePageResult {
        let data: SpaceCheeseData = try await transport.request("/pugv/app/web/season/page", params: [
            ("mid", "\(mid)"), ("pn", "\(page)"), ("ps", "\(pageSize)"), ("web_location", "333.1387")
        ])
        let items = data.items ?? []
        return SpaceCheesePageResult(items: items, hasNext: data.page?.hasNext ?? false)
    }
}
