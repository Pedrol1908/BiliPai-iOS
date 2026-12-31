import Foundation

/// 每周必看期数与期数配置（适配上游 PopularSeriesPeriod / PopularSeriesConfig）
struct PopularSeriesPeriod: Codable, Identifiable {
    var id: Int { number?.value ?? 0 }
    let number: FlexibleInt?
    let subject: String?
    let status: FlexibleInt?
    let name: String?
}

struct PopularSeriesListData: Codable {
    let list: [PopularSeriesPeriod]?
}

struct PopularSeriesConfig: Codable {
    let number: FlexibleInt?
    let subject: String?
    let name: String?
    let label: String?
    let hint: String?
    let cover: String?
}

struct PopularSeriesOneData: Codable {
    let config: PopularSeriesConfig?
    let reminder: String?
    let list: [FeedItem]?
}

extension BiliAPI {
    /// 每周必看期数列表（上游 getWeeklySeriesList / x/web-interface/popular/series/list）
    func weeklySeriesList() async throws -> [PopularSeriesPeriod] {
        let data: PopularSeriesListData = try await transport.request("/x/web-interface/popular/series/list")
        return data.list ?? []
    }

    /// 指定期数的每周必看视频（上游 getWeeklySeriesVideos / x/web-interface/popular/series/one）
    func weeklySeriesOne(number: Int) async throws -> PopularSeriesOneData {
        try await transport.request("/x/web-interface/popular/series/one", params: [("number", "\(number)")])
    }
}
