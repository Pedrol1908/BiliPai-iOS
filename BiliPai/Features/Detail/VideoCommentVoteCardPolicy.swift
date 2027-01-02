import Foundation

/// 上游 video/ui/components/VideoCommentVoteCard.kt 的 Swift 对照：评论投票卡（选项百分比取整、总票数、我的已投选项、截止状态与打开投票弹窗）。
struct VideoCommentVoteOptionSpec: Equatable {
    var id: Int
    var text: String
    var count: Int
    var percent: Int
    var isMine: Bool
}

struct VideoCommentVoteCardSpec: Equatable {
    var title: String
    var totalCount: Int
    var options: [VideoCommentVoteOptionSpec]
    var isClosed: Bool
    var canVote: Bool
    var showsDialogEntry: Bool = true
}

func resolveVideoCommentVoteOptionPercent(count: Int, total: Int) -> Int {
    guard total > 0, count > 0 else { return 0 }
    return Int((Double(count) / Double(total) * 100).rounded())
}

func resolveVideoCommentVoteCardSpec(title: String, options: [(id: Int, text: String, count: Int)], myOptionId: Int?, isClosed: Bool) -> VideoCommentVoteCardSpec {
    let total = options.reduce(0) { $0 + max($1.count, 0) }
    let specs = options.map { VideoCommentVoteOptionSpec(id: $0.id, text: $0.text, count: max($0.count, 0), percent: resolveVideoCommentVoteOptionPercent(count: $0.count, total: total), isMine: myOptionId == $0.id) }
    return VideoCommentVoteCardSpec(title: title, totalCount: total, options: specs, isClosed: isClosed, canVote: !isClosed && myOptionId == nil)
}

func shouldOpenVideoCommentVoteDialog(canVote: Bool) -> Bool { canVote }