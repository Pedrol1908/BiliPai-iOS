import Foundation

/// 上游 live/LiveMatchPlayerGradeSheet.kt 的 Swift 对照：赛事选手评分面板（初始评分、评语、提交条件、评论加载与登录引导）。
struct LiveMatchPlayerGradeSheetSpec: Equatable {
    var playerId: Int64
    var score: Int
    var commentText: String
    var canSubmit: Bool
    var isSubmitting: Bool
    var commentsLoading: Bool
    var requiresLogin: Bool
    var canLoadComments: Bool
}

func resolveLiveMatchPlayerGradeSheetSpec(playerId: Int64, score: Int, commentText: String, loggedIn: Bool, isSubmitting: Bool, commentsLoading: Bool) -> LiveMatchPlayerGradeSheetSpec {
    let trimmed = commentText.trimmingCharacters(in: .whitespacesAndNewlines)
    return LiveMatchPlayerGradeSheetSpec(playerId: playerId, score: min(max(score, 0), 10), commentText: trimmed, canSubmit: loggedIn && !isSubmitting && score > 0 && playerId > 0, isSubmitting: isSubmitting, commentsLoading: commentsLoading, requiresLogin: !loggedIn, canLoadComments: playerId > 0 && !commentsLoading)
}

func resolveLiveMatchPlayerGradeSubmitPayload(score: Int, comment: String) -> (score: Int, comment: String) {
    (min(max(score, 0), 10), comment.trimmingCharacters(in: .whitespacesAndNewlines))
}