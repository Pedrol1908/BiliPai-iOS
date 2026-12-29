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
