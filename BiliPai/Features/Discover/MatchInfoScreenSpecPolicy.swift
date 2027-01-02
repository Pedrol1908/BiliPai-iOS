import Foundation

/// 上游 matchinfo/MatchInfoScreen.kt 的 Swift 对照：赛事详情页（评论类型固定 27 且 cid>0 才初始化评论、标题空回退 w15_match_detail_title、评论弹层可见时驱动导航模糊进度并在关闭归零；加载中居中进度、contest 为空显示错误或 w15_match_empty 与重试按钮（刷新中文案切换）；卡片内边距 16 与 14 间距、标题 2 行省略空回退 w15_match_esports；副标题按状态拼 直播中/已结束+yyyy-MM-dd/即将开始+yyyy-MM-dd HH:mm/时间待定，直播态用主色；比分仅 2..3 状态显示（缺分显示 — : —）否则 VS；按钮按直播中且开播→主色按钮 观看直播、否则房间存在→描边 直播间、回放非空→回放、评论；队徽 50dp 占位、队名空回退 w15_tbd 居中 2 行；playback 中取 BV 正则跳原生视频页）。
let MATCH_INFO_COMMENT_TYPE = 27
let MATCH_INFO_CARD_OUTER_PADDING_H_DP: Float = 16
let MATCH_INFO_CARD_OUTER_PADDING_V_DP: Float = 12
let MATCH_INFO_CARD_INNER_PADDING_DP: Float = 16
let MATCH_INFO_CARD_SECTION_SPACING_DP: Float = 14
let MATCH_INFO_HEADER_SPACING_DP: Float = 4
let MATCH_INFO_ACTIONS_SPACING_DP: Float = 10
let MATCH_INFO_TEAM_SPACING_DP: Float = 8
let MATCH_INFO_TEAM_LOGO_DP: Float = 50
let MATCH_INFO_EMPTY_PADDING_DP: Float = 24
let MATCH_INFO_EMPTY_SPACING_DP: Float = 12
let MATCH_CONTEST_STATUS_LIVING_SPEC = 2
let MATCH_CONTEST_STATUS_FINISHED_SPEC = 3
let MATCH_CONTEST_STATUS_NOT_STARTED_SPEC = 1
let MATCH_INFO_TITLE_RESOURCE = "w15_match_detail_title"
let MATCH_INFO_BACK_RESOURCE = "w15_back"
let MATCH_INFO_EMPTY_RESOURCE = "w15_match_empty"
let MATCH_INFO_RETRY_RESOURCE = "w15_retry"
let MATCH_INFO_REFRESHING_RESOURCE = "w15_refreshing"
let MATCH_INFO_ESPORTS_RESOURCE = "w15_match_esports"
let MATCH_INFO_LIVE_NOW_RESOURCE = "w15_nb_live_now"
let MATCH_INFO_ENDED_PREFIX = "w15_match_ended_prefix"
let MATCH_INFO_UPCOMING_PREFIX = "w15_match_upcoming_prefix"
let MATCH_INFO_TIME_TBD_RESOURCE = "w15_match_time_tbd"
let MATCH_INFO_WATCH_LIVE_RESOURCE = "w15_watch_live"
let MATCH_INFO_LIVE_ROOM_RESOURCE = "w15_live_room"
let MATCH_INFO_REPLAY_RESOURCE = "w15_replay_short"
let MATCH_INFO_COMMENTS_RESOURCE = "w15_comments"
let MATCH_INFO_TBD_RESOURCE = "w15_tbd"

func shouldInitMatchCommentsSpec(showComments: Bool, cid: Int64) -> Bool {
    showComments && cid > 0
}

func resolveMatchCommentShareTitleSpec(seasonTitle: String?) -> String {
    guard let t = seasonTitle, !t.trimmingCharacters(in: .whitespaces).isEmpty else { return "w15_match_detail_title" }
    return t
}

func resolveMatchInfoBodyKindSpec(loading: Bool, hasContest: Bool) -> String {
    if loading { return "loading" }
    if !hasContest { return "empty" }
    return "content"
}

func resolveMatchInfoRetryLabelResourceSpec(refreshing: Bool) -> String {
    refreshing ? MATCH_INFO_REFRESHING_RESOURCE : MATCH_INFO_RETRY_RESOURCE
}

func resolveMatchInfoTitleSpec(seasonTitle: String?) -> String {
    guard let t = seasonTitle, !t.trimmingCharacters(in: .whitespaces).isEmpty else { return "w15_match_esports" }
    return t
}

func resolveMatchInfoStatusSuffixSpec(contestStatus: Int, epochSeconds: Int64, formattedDate: String, formattedDateTime: String) -> String {
    switch contestStatus {
    case MATCH_CONTEST_STATUS_LIVING_SPEC: return "w15_nb_live_now"
    case MATCH_CONTEST_STATUS_FINISHED_SPEC: return "w15_match_ended_prefix" + formattedDate
    case MATCH_CONTEST_STATUS_NOT_STARTED_SPEC: return "w15_match_upcoming_prefix" + formattedDateTime
    default: return "w15_match_time_tbd"
    }
}

func resolveMatchInfoSubtitleSpec(gameStage: String, statusText: String) -> String {
    let stage = gameStage.trimmingCharacters(in: .whitespaces)
    return stage.isEmpty ? statusText : stage + " · " + statusText
}

func isMatchInfoLiveStatusSpec(contestStatus: Int) -> Bool {
    contestStatus == MATCH_CONTEST_STATUS_LIVING_SPEC
}

func resolveMatchInfoScoreTextSpec(contestStatus: Int, homeScore: Int?, awayScore: Int?) -> String {
    if contestStatus >= MATCH_CONTEST_STATUS_LIVING_SPEC && contestStatus <= MATCH_CONTEST_STATUS_FINISHED_SPEC {
        if let h = homeScore, h >= 0, let a = awayScore, a >= 0 { return "\(h) : \(a)" }
        return "— : —"
    }
    return "VS"
}

func resolveMatchInfoTeamNameSpec(title: String?) -> String {
    guard let t = title, !t.trimmingCharacters(in: .whitespaces).isEmpty else { return "w15_tbd" }
    return t
}

func resolveMatchInfoActionButtonsSpec(contestStatus: Int, liveRoom: Int64, playback: String) -> [String] {
    var actions: [String] = []
    if contestStatus == MATCH_CONTEST_STATUS_LIVING_SPEC && liveRoom > 0 { actions.append("watchLive") }
    else if liveRoom > 0 { actions.append("liveRoom") }
    if !playback.trimmingCharacters(in: .whitespaces).isEmpty { actions.append("replay") }
    actions.append("comments")
    return actions
}

func resolveMatchPlaybackBvidSpec(url: String) -> String? {
    // 上游正则：(?:^|/)BV[0-9A-Za-z]{10}(?=$|[/?#])，取最后一段 / 之后内容。
    let pattern = "(?:^|/)BV[0-9A-Za-z]{10}(?=$|[/?#])"
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let ns = url as NSString
    guard let match = regex.firstMatch(in: url, range: NSRange(location: 0, length: ns.length)) else { return nil }
    let value = ns.substring(with: match.range)
    if let idx = value.lastIndex(of: "/") { return String(value[value.index(after: idx)...]) }
    return value
}

func resolveMatchPlaybackTargetSpec(url: String) -> String {
    resolveMatchPlaybackBvidSpec(url: url) != nil ? "video" : "link"
}

func resolveMatchInfoTimeFormatPatternSpec(contestStatus: Int) -> String {
    contestStatus == MATCH_CONTEST_STATUS_FINISHED_SPEC ? "yyyy-MM-dd" : "yyyy-MM-dd HH:mm"
}