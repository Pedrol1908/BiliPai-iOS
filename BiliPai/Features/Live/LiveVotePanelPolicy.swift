import Foundation

/// 上游 live/components/LiveVotePanel.kt 的 Swift 对照：直播投票面板（选项票数百分比取整、总票数 0 时全 0、结束状态、我的已投选项）。
struct LiveVoteOptionSpec: Equatable {
    var id: Int
    var text: String
    var count: Int
    var percent: Int
    var isMine: Bool
}

struct LiveVotePanelSpec: Equatable {
    var title: String
    var totalCount: Int
    var options: [LiveVoteOptionSpec]
    var isClosed: Bool
    var canVote: Bool
}

func resolveLiveVoteOptionPercent(count: Int, total: Int) -> Int {
    guard total > 0, count > 0 else { return 0 }
    return Int((Double(count) / Double(total) * 100).rounded())
}

func resolveLiveVotePanelSpec(title: String, options: [(id: Int, text: String, count: Int)], myOptionId: Int?, isClosed: Bool) -> LiveVotePanelSpec {
    let total = options.reduce(0) { $0 + max($1.count, 0) }
    let specs = options.map { LiveVoteOptionSpec(id: $0.id, text: $0.text, count: max($0.count, 0), percent: resolveLiveVoteOptionPercent(count: $0.count, total: total), isMine: myOptionId == $0.id) }
    return LiveVotePanelSpec(title: title, totalCount: total, options: specs, isClosed: isClosed, canVote: !isClosed && myOptionId == nil)
}

func shouldShowLiveVoteAsEnded(isClosed: Bool) -> Bool { isClosed }