import Foundation

// MARK: - 直播高能榜（适配上游 LiveContributionRankItem / queryContributionRank）
struct LiveContributionMedalInfo: Codable {
    let medalName: String?
    let level: FlexibleInt?
}

struct LiveContributionRankItem: Codable, Identifiable {
    var id: Int { uid?.value ?? 0 }
    let uid: FlexibleInt?
    let name: String?
    let face: String?
    let rank: FlexibleInt?
    let score: FlexibleInt?
    let medalInfo: LiveContributionMedalInfo?
}

struct LiveContributionRankPayload: Codable {
    let item: [LiveContributionRankItem]?
}
