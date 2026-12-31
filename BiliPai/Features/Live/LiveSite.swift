import Foundation

/// 上游 LiveSite.kt 的 Swift 对照：第三方直播站点抽象、分类/房间/详情/画质/流模型。
protocol LiveSite {
    var id: String { get }
    var displayName: String { get }
    func getCategories() async -> Result<[LiveSiteCategory], Error>
    func getRecommendRooms(page: Int) async -> Result<LiveSiteRoomPage, Error>
    func getCategoryRooms(areaId: String, page: Int) async -> Result<LiveSiteRoomPage, Error>
    func searchRooms(keyword: String, page: Int) async -> Result<LiveSiteRoomPage, Error>
    func getRoomDetail(roomId: String) async -> Result<LiveSiteRoomDetail, Error>
    func getPlayUrls(detail: LiveSiteRoomDetail, qualityId: String?) async -> Result<[LiveSiteStream], Error>
}

struct LiveSiteCategory: Codable, Equatable {
    var id: String
    var name: String
    var areas: [LiveSiteArea] = []
}

struct LiveSiteArea: Codable, Equatable {
    var id: String
    var name: String
    var pic: String = ""
}

struct LiveSiteRoom: Codable, Equatable {
    var roomId: String
    var title: String
    var nick: String
    var cover: String
    var avatar: String = ""
    var area: String = ""
    var watching: String = ""
    var live: Bool = true
}

struct LiveSiteRoomPage: Codable, Equatable {
    var items: [LiveSiteRoom]
    var hasMore: Bool
}

struct LiveSiteQuality: Codable, Equatable {
    var id: String
    var name: String
}

struct LiveSiteRoomDetail: Codable, Equatable {
    var roomId: String
    var title: String
    var nick: String
    var cover: String
    var avatar: String = ""
    var area: String = ""
    var watching: String = ""
    var live: Bool
    var notice: String = ""
    var introduction: String = ""
    var qualities: [LiveSiteQuality] = []
    var playData: String = ""
}

struct LiveSiteStream: Codable, Equatable {
    var url: String
    var title: String = "线路"
    var contentType: String? = nil
    var headers: [String: String] = [:]
}