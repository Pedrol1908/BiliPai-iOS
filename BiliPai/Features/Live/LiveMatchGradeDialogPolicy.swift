import Foundation

/// 上游 live/LiveMatchGradeDialog.kt 的 Swift 对照：赛事评分弹窗（未登录引导、直播/视频/评论跳转、评分条目加载与错误态）。
struct LiveMatchGradeDialogSpec: Equatable {
    var contestId: Int64
    var requiresLogin: Bool
    var isLoading: Bool
    var error: String?
    var ratings: [String]
    var canOpenLive: Bool
    var canOpenVideo: Bool
    var canComment: Bool
}

func resolveLiveMatchGradeDialogSpec(contestId: Int64, loggedIn: Bool, loading: Bool, error: String?, ratings: [String], liveRoomId: Int64?, bvid: String?) -> LiveMatchGradeDialogSpec {
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let hasVideo = !(bvid?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    return LiveMatchGradeDialogSpec(contestId: contestId, requiresLogin: !loggedIn, isLoading: loading, error: trimmed.isEmpty ? nil : trimmed, ratings: ratings, canOpenLive: (liveRoomId ?? 0) > 0, canOpenVideo: hasVideo, canComment: loggedIn && contestId > 0)
}

func shouldPromptLiveMatchLogin(loggedIn: Bool, actionRequiresLogin: Bool) -> Bool { !loggedIn && actionRequiresLogin }