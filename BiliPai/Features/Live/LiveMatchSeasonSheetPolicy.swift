import Foundation

/// 上游 live/LiveMatchSeasonSheet.kt 的 Swift 对照：赛事赛季弹层（ViewModel 键 live-match-season，进入 start(seasonId)、销毁 stop；面板高度上限 0.85 屏高并让导航栏；阶段仅取 series.visible 为真的项，选中阶段按赛季 id 记忆并在无匹配时回退首项；标题空回退 w12_match_season_detail；刷新按钮在加载或赛程加载中禁用；赛季起止时间以 yyyy.MM.dd 显示；榜单/全部赛事两页签在强制关闭玻璃的配置下渲染；榜单态五分支（加载 24dp、错误+重试 w12_retry、无阶段 w12_match_no_stage_data、阶段标题由 title/subtitle 去重以 · 连接并回退 w12_match_stage_fallback、淘汰赛有子节点时显示滚动提示与对阵图否则平铺卡片、分组表列 排名44/队伍144+24徽标+8距/各数值56 且按 showDraws/showSmallScore 增减列）；全部赛事页签按 id 键、末尾按 加载中/错误重试 w12_match_retry_schedule/空 w12_match_season_no_contests/更多 w12_load_more 分支；条目赛程键优先 contest:ID 否则 pair:stage:homeId:awayId:homeName:awayName）。
let LIVE_MATCH_SEASON_SHEET_MAX_HEIGHT_FRACTION: Float = 0.85
let LIVE_MATCH_SEASON_VM_KEY = "live-match-season"
let LIVE_MATCH_SEASON_PADDING_DP: Float = 16
let LIVE_MATCH_SEASON_SECTION_SPACING_DP: Float = 8
let LIVE_MATCH_SEASON_LIST_SPACING_DP: Float = 12
let LIVE_MATCH_SEASON_COLUMN_RANK_WIDTH_DP: Float = 44
let LIVE_MATCH_SEASON_COLUMN_TEAM_WIDTH_DP: Float = 144
let LIVE_MATCH_SEASON_COLUMN_VALUE_WIDTH_DP: Float = 56
let LIVE_MATCH_SEASON_TEAM_ICON_DP: Float = 24
let LIVE_MATCH_SEASON_TEAM_ICON_GAP_DP: Float = 8
let LIVE_MATCH_SEASON_TABLE_PADDING_DP: Float = 12
let LIVE_MATCH_SEASON_TABLE_SPACING_DP: Float = 8
let LIVE_MATCH_SEASON_DATE_PATTERN = "yyyy.MM.dd"
let LIVE_MATCH_SEASON_TITLE_FALLBACK_RESOURCE = "w12_match_season_detail"
let LIVE_MATCH_SEASON_STAGE_FALLBACK_TEXT = "比赛阶段"
let LIVE_MATCH_SEASON_TAB_STANDINGS_RESOURCE = "w12_match_tab_standings"
let LIVE_MATCH_SEASON_TAB_CONTESTS_RESOURCE = "w12_match_tab_all_contests"
let LIVE_MATCH_SEASON_REFRESH_RESOURCE = "w12_refresh"
let LIVE_MATCH_SEASON_CLOSE_RESOURCE = "w12_close"
let LIVE_MATCH_SEASON_RETRY_RESOURCE = "w12_retry"
let LIVE_MATCH_SEASON_NO_STAGE_RESOURCE = "w12_match_no_stage_data"
let LIVE_MATCH_SEASON_NO_BRACKET_RESOURCE = "w12_match_stage_no_bracket"
let LIVE_MATCH_SEASON_BRACKET_HINT_RESOURCE = "w12_match_bracket_scroll_hint"
let LIVE_MATCH_SEASON_TBD_RESOURCE = "w12_match_tbd"
let LIVE_MATCH_SEASON_RETRY_SCHEDULE_RESOURCE = "w12_match_retry_schedule"
let LIVE_MATCH_SEASON_NO_CONTESTS_RESOURCE = "w12_match_season_no_contests"
let LIVE_MATCH_SEASON_LOAD_MORE_RESOURCE = "w12_load_more"

func resolveLiveMatchSeasonSheetMaxHeightDpSpec(screenHeightDp: Float) -> Float {
    screenHeightDp * LIVE_MATCH_SEASON_SHEET_MAX_HEIGHT_FRACTION
}

func shouldRefreshLiveMatchSeasonSpec(loading: Bool, scheduleLoading: Bool) -> Bool {
    !loading && !scheduleLoading
}

func resolveLiveMatchSeasonActiveStageIdSpec(stageIds: [Int64], selectedStageId: Int64) -> Int64? {
    if let hit = stageIds.first(where: { $0 == selectedStageId }) { return hit }
    return stageIds.first
}

func resolveLiveMatchStageTitleSpec(title: String?, subtitle: String?) -> String {
    var parts: [String] = []
    if let t = title, !t.trimmingCharacters(in: .whitespaces).isEmpty { parts.append(t) }
    if let s = subtitle, !s.trimmingCharacters(in: .whitespaces).isEmpty, !parts.contains(s) { parts.append(s) }
    return parts.isEmpty ? LIVE_MATCH_SEASON_STAGE_FALLBACK_TEXT : parts.joined(separator: " · ")
}

func resolveLiveMatchStageContentKindSpec(hasChildrenBracket: Bool, bracketCount: Int) -> String {
    if hasChildrenBracket { return "bracket" }
    if bracketCount > 0 { return "flatBracket" }
    return "noBracket"
}

func resolveLiveMatchBracketItemKindSpec(hasContest: Bool) -> String {
    hasContest ? "match_card" : "match_placeholder"
}

func resolveLiveMatchBracketRenderKeySpec(contestId: Int64?, stage: String?, homeId: Int64?, awayId: Int64?, homeName: String?, awayName: String?) -> String {
    if let id = contestId, id > 0 { return "contest:\(id)" }
    return "pair:\(stage ?? ""):\(homeId ?? 0):\(awayId ?? 0):\(homeName ?? ""):\(awayName ?? "")"
}

func resolveLiveMatchContestKeySpec(id: Int64) -> String {
    "contest:\(id)"
}

func resolveLiveMatchStandingColumnsSpec(showDraws: Bool, showSmallScore: Bool) -> [String] {
    var cols = ["rank", "team", "wins", "losses"]
    if showDraws { cols.append("draws") }
    cols.append("points")
    if showSmallScore { cols.append("diff") }
    return cols
}

func resolveLiveMatchStandingValueTextSpec(_ value: Int?) -> String {
    value.map { String($0) } ?? "—"
}

func resolveLiveMatchContestPlaceholderSpec(homeName: String?, awayName: String?, tbdText: String) -> String {
    let home = (homeName ?? "").trimmingCharacters(in: .whitespaces).isEmpty ? tbdText : (homeName ?? "")
    let away = (awayName ?? "").trimmingCharacters(in: .whitespaces).isEmpty ? tbdText : (awayName ?? "")
    return "\(home) VS \(away)"
}

func resolveLiveMatchSeasonFooterKindSpec(scheduleLoading: Bool, scheduleError: String?, contestCount: Int, hasMore: Bool) -> String {
    if scheduleLoading { return "loading" }
    if scheduleError != nil { return "error" }
    if contestCount == 0 { return "empty" }
    if hasMore { return "more" }
    return "none"
}

func shouldOpenLiveMatchGradesSpec(selectedGradeContest: Int64) -> Bool {
    selectedGradeContest > 0
}

func resolveLiveMatchSeasonDateRangeSpec(startSec: Int64, endSec: Int64, formattedStart: String, formattedEnd: String) -> String? {
    (startSec > 0 && endSec > 0) ? "\(formattedStart) — \(formattedEnd)" : nil
}

func resolveLiveMatchSeasonSheetTitleSpec(seasonTitle: String?) -> String {
    guard let t = seasonTitle, !t.trimmingCharacters(in: .whitespaces).isEmpty else { return "w12_match_season_detail" }
    return t
}