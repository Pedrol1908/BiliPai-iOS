import Foundation

/// 直播搜索结果（适配上游 LiveRoomSearchItem）
struct LiveSearchRoom: Codable, Identifiable {
    var id: Int { roomid?.value ?? 0 }
    let roomid: FlexibleInt?
    let uid: FlexibleInt?
    let title: String?
    let uname: String?
    let uface: String?
    let cover: String?
    let userCover: String?
    let online: FlexibleInt?
    let liveStatus: FlexibleInt?
    let shortId: FlexibleInt?
    let areaV2Name: String?
    let areaV2ParentName: String?
    let cateName: String?
    let tags: String?

    var displayCover: String? { (cover?.isEmpty == false ? cover : userCover) ?? userCover }
    var isLiving: Bool { (liveStatus?.value ?? 0) == 1 }
    var displayArea: String {
        let parent = areaV2ParentName ?? ""
        let name = areaV2Name ?? cateName ?? ""
        if parent.isEmpty { return name.isEmpty ? "直播" : name }
        if name.isEmpty { return parent }
        return "\(parent) · \(name)"
    }

    var asLiveRoom: LiveRoom {
        LiveRoom(roomid: roomid, uid: uid, uname: uname, title: title, userCover: userCover ?? cover, cover: cover ?? userCover, online: online, areaName: areaV2Name ?? cateName, parentAreaName: areaV2ParentName, liveStatus: liveStatus)
    }
}

struct LiveSearchPayload: Codable {
    let result: [LiveSearchRoom]?
    let numPages: FlexibleInt?
    let numResults: FlexibleInt?
    let pagesize: FlexibleInt?
}