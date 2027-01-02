import Foundation

/// 上游 live/LiveMatchGradeViewModel.kt 的 Swift 对照：赛事选手评分 ViewModel（状态默认 contestId 0/game 1/loading true/availableGames 1/submissionVersion 0，评论默认 mode 3/end false；isCurrent 同时校验 contestId+game+account 与当前登录身份；load 先停旧请求、同 contestId 保留 knownGames、响应 code 非 0 回退 w12_match_grade_load_failed、data 空报 w12_match_grade_data_empty、可用局数 max(known, currentGame ?? 1) 钳到 1..99 并取 max 合并；showComments 门控 aid>0、gradeId 数字>0、more 需同 grade 且未加载未结束、分页 cursor 空或与请求 offset 相同即视为到底并按 rpid 去重；submit 门控 submitting/loading/身份/选手存在/评分档位/文本 1000 字，未登录提示请先登录后参与评分和评论，-101 过期，84088 未开始，成功后本地回显评分、评论提交递增 submissionVersion 并刷新评分，刷新失败提示统计暂未刷新；finally 复位 submitting）。
struct LiveMatchGradeStateSpec: Equatable {
    var contestId: Int64 = 0
    var game: Int = 1
    var dataKey: String? = nil
    var loading: Bool = true
    var error: String? = nil
    var availableGames: Int = 1
    var submitting: Bool = false
    var feedback: String? = nil
    var feedbackPlayerId: Int64 = 0
    var requiresLogin: Bool = false
    var submissionVersion: Int = 0
}

struct LiveMatchGradeCommentsSpec: Equatable {
    var gradeId: String = ""
    var mode: Int = 3
    var loading: Bool = false
    var error: String? = nil
    var offset: String = ""
    var end: Bool = false
}

let LIVE_MATCH_GRADE_SCORE_INVALID_CODE = 84088
let LIVE_MATCH_GRADE_NOT_LOGGED_CODE = -101
let LIVE_MATCH_GRADE_MESSAGE_MAX_LENGTH = 1000
let LIVE_MATCH_GRADE_GAMES_MIN = 1
let LIVE_MATCH_GRADE_GAMES_MAX = 99
let LIVE_MATCH_GRADE_DEFAULT_COMMENT_MODE = 3

let LIVE_MATCH_GRADE_ERR_LOAD_FAILED = "w12_match_grade_load_failed"
let LIVE_MATCH_GRADE_ERR_DATA_EMPTY = "w12_match_grade_data_empty"
let LIVE_MATCH_GRADE_ERR_COMMENTS_LOAD_FAILED = "w12_match_grade_comments_load_failed"
let LIVE_MATCH_GRADE_ERR_COMMENTS_LOAD_FAILED_CODE_FMT = "w12_match_grade_comments_load_failed_code_fmt"
let LIVE_MATCH_GRADE_ERR_COMMENTS_EMPTY = "w12_match_grade_comments_empty"
let LIVE_MATCH_GRADE_ERR_LOGIN_TO_RATE = "w12_match_login_to_rate_comment"
let LIVE_MATCH_GRADE_ERR_LOGIN_EXPIRED = "w12_match_login_expired"
let LIVE_MATCH_GRADE_ERR_NOT_STARTED = "w12_match_not_started_cannot_rate"
let LIVE_MATCH_GRADE_ERR_SUBMIT_FAILED_CODE_FMT = "w12_match_submit_failed_code_fmt"
let LIVE_MATCH_GRADE_ERR_SUBMIT_UNCONFIRMED = "w12_match_submit_unconfirmed"
let LIVE_MATCH_GRADE_MSG_RATING_SUBMITTED = "w12_match_rating_submitted"
let LIVE_MATCH_GRADE_MSG_COMMENT_PUBLISHED = "w12_match_rating_comment_published"
let LIVE_MATCH_GRADE_MSG_STATS_PENDING = "w12_match_submitted_stats_pending"

func resolveLiveMatchGradeKnownGamesSpec(currentContestId: Int64, stateContestId: Int64, stateAvailableGames: Int) -> Int {
    currentContestId == stateContestId ? max(stateAvailableGames, 1) : 1
}

func resolveLiveMatchGradeGamesCountSpec(knownGames: Int, currentGameFromResponse: Int?) -> Int {
    let resolved = max(knownGames, currentGameFromResponse ?? 1)
    return min(max(resolved, LIVE_MATCH_GRADE_GAMES_MIN), LIVE_MATCH_GRADE_GAMES_MAX)
}

func resolveLiveMatchGradeLoadErrorSpec(responseCode: Int, message: String, fallback: String) -> String {
    if responseCode == 0 { return "" }
    let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? fallback : message
}

func resolveLiveMatchGradeCommentsErrorSpec(code: Int, message: String) -> String {
    let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "评分评论加载失败（\(code)）" : message
}

func resolveLiveMatchGradeSubmitCodeMessageSpec(code: Int, serverMessage: String) -> String {
    switch code {
    case LIVE_MATCH_GRADE_NOT_LOGGED_CODE: return "登录已过期，请重新登录"
    case LIVE_MATCH_GRADE_SCORE_INVALID_CODE: return "比赛尚未开始，暂不能评分"
    default:
        let trimmed = serverMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "提交失败（\(code)）" : serverMessage
    }
}

func didLiveMatchGradeRequireLoginSpec(code: Int) -> Bool {
    code == LIVE_MATCH_GRADE_NOT_LOGGED_CODE
}

func shouldBlockLiveMatchGradeSubmitSpec(submitting: Bool, loading: Bool, current: Bool) -> Bool {
    submitting || loading || !current
}

func canSubmitLiveMatchGradeTextSpec(scoreInRatingScores: Bool, messageLength: Int) -> Bool {
    scoreInRatingScores && messageLength <= LIVE_MATCH_GRADE_MESSAGE_MAX_LENGTH
}

func resolveLiveMatchGradeMissingLoginFeedbackSpec() -> (message: String, requiresLogin: Bool) {
    ("请先登录后参与评分和评论", true)
}

func shouldAllowGradeCommentMoreSpec(more: Bool, sameGradeId: Bool, previousLoading: Bool, previousEnd: Bool) -> Bool {
    if !more { return true }
    return sameGradeId && !previousLoading && !previousEnd
}

func resolveLiveMatchGradeCommentsBaseSpec(existing: LiveMatchGradeCommentsSpec, gradeId: String, mode: Int, more: Bool) -> LiveMatchGradeCommentsSpec {
    if more && existing.gradeId == gradeId { return existing }
    return LiveMatchGradeCommentsSpec(gradeId: gradeId, mode: mode)
}

func isLiveMatchGradeCommentsReachedEndSpec(cursorIsEnd: Bool, nextOffset: String, requestOffset: String) -> Bool {
    if cursorIsEnd { return true }
    let next = nextOffset.trimmingCharacters(in: .whitespacesAndNewlines)
    if next.isEmpty { return true }
    return next == requestOffset
}

func resolveLiveMatchGradeFeedbackSpec(messageBlank: Bool) -> String {
    messageBlank ? "评分已提交" : "评分评论已发布"
}

func resolveLiveMatchGradeSubmissionVersionDeltaSpec(messageBlank: Bool) -> Int {
    messageBlank ? 0 : 1
}

func resolveLiveMatchGradeRefreshFailureFeedbackSpec() -> String {
    "提交成功，最新统计暂未刷新"
}

func resolveLiveMatchGradeSubmitCatchFeedbackSpec(accepted: Bool, errorMessage: String?) -> String {
    if accepted { return "提交成功，最新统计暂未刷新" }
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "提交结果未确认，请刷新评分后再决定是否重试" : (errorMessage ?? "")
}

func resolveLiveMatchGradeCommentsQueryParamsSpec(aid: Int64, gradeId: String, offset: String, mode: Int) -> String {
    "aid=\(aid)&grade_id=\(gradeId)&offset=\(offset)&mode=\(mode)"
}

func resolveLiveMatchGradeSubmitFieldsSpec(contestId: Int64, game: Int, playerId: Int64, score: Int, csrf: String) -> String {
    "contest_id=\(contestId)&game=\(game)&player_id=\(playerId)&score=\(score)&csrf=\(csrf)"
}

func resolveLiveMatchGradeCommentFieldsSpec(aid: Int64, gradeId: String, score: Int, message: String, csrf: String) -> String {
    "aid=\(aid)&grade_id=\(gradeId)&score=\(score)&message=\(message)&csrf=\(csrf)"
}

func resolveLiveMatchGradeCookieJoinSpec(entries: [(String, String)]) -> String {
    entries.map { "\($0.0)=\($0.1)" }.joined(separator: "; ")
}