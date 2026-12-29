import Foundation

/// 直播父分区（适配上游 LiveAreaParent / room/v1/Area/getList）
struct LiveAreaParent: Codable, Identifiable {
    let areaId: FlexibleInt?
    let name: String?
    let list: [LiveAreaChild]?

    enum CodingKeys: String, CodingKey {
        case areaId = "id"
        case name
        case list
    }

    var id: Int { areaId?.value ?? 0 }
}

/// 直播子分区（适配上游 LiveAreaChild）
struct LiveAreaChild: Codable, Identifiable {
    let childId: String?
    let parentId: String?
    let name: String?
    let pic: String?

    enum CodingKeys: String, CodingKey {
        case childId = "id"
        case parentId
        case name
        case pic
    }

    var id: String { childId ?? name ?? UUID().uuidString }
    var numericID: Int { Int(childId ?? "") ?? 0 }
}

/// 关注的直播房间（适配上游 FollowedLiveRoom / getFollowedLive）
struct FollowedLiveRoom: Codable { 
    let roomid: FlexibleInt?
    let uid: FlexibleInt?
    let title: String?
    let uname: String?
    let face: String?
    let cover: String?
    let roomCover: String?
    let userCover: String?
    let systemCover: String?
    let online: FlexibleInt?
    let popularity: FlexibleInt?
    let attention: FlexibleInt?
    let textSmall: String?
    let textLarge: String?
    let areaName: String?
    let liveStatus: FlexibleInt?
    let liveTime: FlexibleInt?

    /// 解析「1.2万」「3.4亿」等直播人气文本（对齐上游 parseLiveViewerCountText）
    static func parseViewerCount(_ text: String?) -> Int {
        guard let raw = text?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else { return 0 }
        var multiplier = 1.0
        var numberPart = raw
        if raw.hasSuffix("万") { multiplier = 10000; numberPart = String(raw.dropLast()) }
        else if raw.hasSuffix("亿") { multiplier = 100000000; numberPart = String(raw.dropLast()) }
        let cleaned = numberPart.replacingOccurrences(of: ",", with: "")
        guard let value = Double(cleaned) else { return Int(raw) ?? 0 }
        return Int(value * multiplier)
    }

    func toLiveRoom() -> LiveRoom {
        let candidates = [cover, roomCover, userCover, systemCover, face]
        let validCover = candidates.compactMap { $0 }.first(where: { !$0.isEmpty }) ?? ""
        let topLevelTextCount = Self.parseViewerCount(textSmall) > 0 ? Self.parseViewerCount(textSmall) : Self.parseViewerCount(textLarge)
        let popularityValue = popularity?.value ?? 0
        let onlineValue = online?.value ?? 0
        let validOnline = topLevelTextCount > 0 ? topLevelTextCount : (popularityValue > 0 ? popularityValue : onlineValue)
        let userCoverValue = (userCover?.isEmpty == false) ? (userCover ?? validCover) : validCover
        return LiveRoom(
            roomid: roomid, uid: uid, uname: uname, title: title,
            userCover: userCoverValue, cover: validCover, online: FlexibleInt(validOnline),
            areaName: areaName, parentAreaName: nil, liveStatus: liveStatus
        )
    }
}

struct FollowedLivePayload: Codable {
    let list: [FollowedLiveRoom]?
    let livingNum: FlexibleInt?
    let notLivingNum: FlexibleInt?
    let totalPage: FlexibleInt?
    let pageSize: FlexibleInt?
}
