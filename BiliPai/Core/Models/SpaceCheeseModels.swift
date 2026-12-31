import Foundation

// MARK: - 空间课堂（适配上游 SpaceCheeseResponse / SpaceCheeseItem）
struct SpaceCheeseItem: Codable, Identifiable {
    let cover: String?
    let marks: [String]?
    let seasonId: FlexibleInt?
    let status: String?
    let title: String?
    let ctime: String?

    enum CodingKeys: String, CodingKey {
        case cover, marks, status, title, ctime
        case seasonId = "season_id"
    }

    var id: Int { seasonId?.value ?? 0 }
    var displayTitle: String {
        if let t = title, !t.isEmpty { return t }
        return "课堂课程"
    }
    var displayURL: String {
        "https://www.bilibili.com/cheese/play/ss\(seasonId?.value ?? 0)"
    }
}

struct SpaceCheesePage: Codable {
    let next: Bool?
    var hasNext: Bool { next ?? false }
}

struct SpaceCheeseData: Codable {
    let items: [SpaceCheeseItem]?
    let page: SpaceCheesePage?
}

struct SpaceCheesePageResult {
    let items: [SpaceCheeseItem]
    let hasNext: Bool
}
