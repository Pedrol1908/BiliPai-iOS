import Foundation

// MARK: - UP主合集与系列（适配上游 SpaceModels.kt SeasonItem/SeriesItem/SeasonArchiveItem）
struct SeasonMeta: Codable {
    let seasonId: FlexibleInt?
    let name: String?
    let cover: String?
    let total: FlexibleInt?
    let description: String?
    let mid: FlexibleInt?
}

struct SeriesMeta: Codable {
    let seriesId: FlexibleInt?
    let name: String?
    let cover: String?
    let total: FlexibleInt?
    let description: String?
    let creator: String?
    let mid: FlexibleInt?
}

struct SeasonArchiveStat: Codable {
    let view: FlexibleInt?
    let danmaku: FlexibleInt?
    let reply: FlexibleInt?
}

struct SeasonArchiveItem: Codable, Identifiable {
    var id: String { (bvid?.isEmpty == false ? bvid : nil) ?? "aid-\(aid?.value ?? 0)" }
    let aid: FlexibleInt?
    let bvid: String?
    let title: String?
    let pic: String?
    let author: String?
    let duration: FlexibleInt?
    let pubdate: FlexibleInt?
    let stat: SeasonArchiveStat?
}

struct SeasonItem: Codable, Identifiable {
    var id: Int { meta?.seasonId?.value ?? 0 }
    let meta: SeasonMeta?
    let archives: [SeasonArchiveItem]?
}

struct SeriesItem: Codable, Identifiable {
    var id: Int { meta?.seriesId?.value ?? 0 }
    let meta: SeriesMeta?
    let archives: [SeasonArchiveItem]?
}

struct SeasonsSeriesItems: Codable {
    let seasonsList: [SeasonItem]?
    let seriesList: [SeriesItem]?
}

struct SeasonsSeriesData: Codable {
    let itemsLists: SeasonsSeriesItems?
}

struct SeasonArchivesData: Codable {
    let aids: [FlexibleInt]?
    let archives: [SeasonArchiveItem]?
    let meta: SeasonMeta?
    let page: SeasonArchivesPage?
}

struct SeasonArchivesPage: Codable {
    let pageNum: FlexibleInt?
    let pageSize: FlexibleInt?
    let total: FlexibleInt?
}
