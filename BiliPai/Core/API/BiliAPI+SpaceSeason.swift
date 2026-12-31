import Foundation

extension BiliAPI {
    /// UP主合集与系列列表（上游 getSeasonsSeriesList / x/polymer/web-space/seasons_series_list）
    func spaceSeasonsSeries(mid: Int, page: Int = 1, pageSize: Int = 20) async throws -> SeasonsSeriesItems {
        let data: SeasonsSeriesData = try await transport.request("/x/polymer/web-space/seasons_series_list", params: [
            ("mid", "\(mid)"), ("page_num", "\(page)"), ("page_size", "\(pageSize)")
        ])
        return data.itemsLists ?? SeasonsSeriesItems(seasonsList: [], seriesList: [])
    }

    /// 合集内视频列表（上游 getSeasonArchives / x/polymer/web-space/seasons_archives_list）
    func spaceSeasonArchives(mid: Int, seasonID: Int, page: Int = 1, pageSize: Int = 30, reverse: Bool = false) async throws -> [SeasonArchiveItem] {
        let data: SeasonArchivesData = try await transport.request("/x/polymer/web-space/seasons_archives_list", params: [
            ("mid", "\(mid)"), ("season_id", "\(seasonID)"), ("page_num", "\(page)"),
            ("page_size", "\(pageSize)"), ("sort_reverse", reverse ? "true" : "false"), ("web_location", "333.1387")
        ])
        return data.archives ?? []
    }

    /// 系列内视频列表（上游 getSeriesArchives / x/series/archives）
    func spaceSeriesArchives(mid: Int, seriesID: Int, page: Int = 1, pageSize: Int = 30) async throws -> [SeasonArchiveItem] {
        let data: SeasonArchivesData = try await transport.request("/x/series/archives", params: [
            ("mid", "\(mid)"), ("series_id", "\(seriesID)"), ("pn", "\(page)"),
            ("ps", "\(pageSize)"), ("sort", "desc"), ("web_location", "333.1387")
        ])
        return data.archives ?? []
    }
}
