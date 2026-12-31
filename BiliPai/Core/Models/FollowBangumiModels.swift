import Foundation

// MARK: - 我的追番（适配上游 MyFollowBangumiResponse / FollowBangumiItem）
struct FollowBangumiItem: Codable, Identifiable {
    var id: Int { seasonId?.value ?? 0 }
    let seasonId: FlexibleInt?
    let mediaId: FlexibleInt?
    let title: String?
    let cover: String?
    let squareCover: String?
    let evaluate: String?
    let seasonTypeName: String?
    let seasonType: FlexibleInt?
    let badge: String?
    let badgeType: FlexibleInt?
    let progress: String?
    let isFinish: FlexibleInt?
    let followStatus: FlexibleInt?
    let total: FlexibleInt?
    let firstEp: FlexibleInt?
    let url: String?

    var displayCover: String {
        if let s = squareCover, !s.isEmpty { return s }
        return cover ?? ""
    }
}

struct MyFollowBangumiData: Codable {
    let total: FlexibleInt?
    let pn: FlexibleInt?
    let ps: FlexibleInt?
    let list: [FollowBangumiItem]?
}
