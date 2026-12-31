import Foundation

/// 直播间互动投票（适配上游 LiveVoteInfo / LiveVoteOption / parseLiveVotePanel & parseLiveVoteHistory）
struct LiveVoteOption: Identifiable, Hashable {
    let id: Int
    let description: String
    let percent: Double
}

struct LiveVoteInfo: Identifiable, Hashable {
    var id: Int64 { interactionId }
    let status: Int
    let question: String
    let options: [LiveVoteOption]
    let durationMillis: Int64
    let remainingMillis: Int64
    let resultText: String
    let endTimeText: String
    let interactionId: Int64

    var remainingText: String {
        let total = max(0, Int(remainingMillis / 1000))
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

struct LiveVoteSnapshot {
    let current: LiveVoteInfo?
    let history: [LiveVoteInfo]
}
