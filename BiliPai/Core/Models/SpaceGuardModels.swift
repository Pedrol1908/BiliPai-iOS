import Foundation

// MARK: - 空间大航海 / 舰队（适配上游 SpaceMemberGuardResponse / SpaceGuardMemberItem）
struct SpaceGuardMemberItem: Codable, Identifiable {
    let uid: FlexibleInt?
    let username: String?
    let face: String?
    let guardLevel: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case uid, username, face
        case guardLevel = "guard_level"
    }

    var id: Int { uid?.value ?? 0 }
    var displayName: String {
        if let name = username, !name.isEmpty { return name }
        return "用户 \(uid?.value ?? 0)"
    }
    var guardTitle: String {
        switch guardLevel?.value ?? 0 {
        case 1: return "总督"
        case 2: return "提督"
        case 3: return "舰长"
        default: return "舰队成员"
        }
    }
}

struct SpaceMemberGuardData: Codable {
    let guardTopList: [SpaceGuardMemberItem]?
    let hasMore: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case guardTopList = "guard_top_list"
        case hasMore = "has_more"
    }
}

struct SpaceMemberGuardPage {
    let list: [SpaceGuardMemberItem]
    let hasMore: Bool
}
