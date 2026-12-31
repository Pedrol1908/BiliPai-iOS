import Foundation

// MARK: - 空间充电排行（适配上游 SpaceUpowerRankResponse / SpaceUpowerRankData）
struct SpaceUpowerRankItem: Codable, Identifiable {
    let mid: FlexibleInt?
    let nickname: String?
    let avatar: String?
    let day: FlexibleInt?

    var id: Int { mid?.value ?? 0 }
    var displayName: String {
        if let n = nickname, !n.isEmpty { return n }
        return "用户 \(mid?.value ?? 0)"
    }
}

struct SpaceUpowerLevelInfo: Codable, Identifiable {
    let privilegeType: FlexibleInt?
    let name: String?
    let memberTotal: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case name
        case privilegeType = "privilege_type"
        case memberTotal = "member_total"
    }

    var id: Int { privilegeType?.value ?? 0 }
    var displayName: String {
        if let n = name, !n.isEmpty { return n }
        return "档位 \(privilegeType?.value ?? 0)"
    }
}

struct SpaceUpowerRankData: Codable {
    let rankInfo: [SpaceUpowerRankItem]?
    let privilegeType: FlexibleInt?
    let tabs: [FlexibleInt]?
    let levelInfo: [SpaceUpowerLevelInfo]?

    enum CodingKeys: String, CodingKey {
        case tabs
        case rankInfo = "rank_info"
        case privilegeType = "privilege_type"
        case levelInfo = "level_info"
    }

    var items: [SpaceUpowerRankItem] { rankInfo ?? [] }
    var levels: [SpaceUpowerLevelInfo] { levelInfo ?? [] }
}
