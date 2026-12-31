import Foundation

// MARK: - 番剧索引筛选（适配上游 BangumiIndexData / BangumiIndexConditionData）
struct BangumiIndexData: Codable {
    let hasNext: FlexibleInt?
    let list: [BangumiItem]?
    let num: FlexibleInt?
    let size: FlexibleInt?
    let total: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case list, num, size, total
        case hasNext = "has_next"
    }

    var hasMore: Bool { (hasNext?.value ?? 0) == 1 }
}

struct BangumiIndexConditionValue: Codable, Identifiable {
    var id: String { (keyword ?? "") + "-" + (name ?? "") }
    let keyword: String?
    let name: String?
}

struct BangumiIndexConditionFilter: Codable, Identifiable {
    var id: String { field ?? name ?? UUID().uuidString }
    let field: String?
    let name: String?
    let values: [BangumiIndexConditionValue]?
}

struct BangumiIndexConditionOrder: Codable, Identifiable {
    var id: String { (field ?? name ?? "") + "-" + (sort ?? "") }
    let field: String?
    let name: String?
    let sort: String?

    var sortValue: Int { Int(sort ?? "") ?? 3 }
}

struct BangumiIndexConditionData: Codable {
    let filter: [BangumiIndexConditionFilter]?
    let order: [BangumiIndexConditionOrder]?
}
