import Foundation

struct RelationUser: Codable, Identifiable {
    var id: Int { mid?.value ?? 0 }
    let mid: FlexibleInt?
    let uname: String?
    let face: String?
    let sign: String?
    let official: RelationOfficial?
    let vipType: FlexibleInt?
}

struct RelationOfficial: Codable {
    let title: String?
}

struct RelationPayload: Codable {
    let list: [RelationUser]?
}

struct UserStatPayload: Codable {
    let following: FlexibleInt?
    let follower: FlexibleInt?
    let dynamic_count: FlexibleInt?
}