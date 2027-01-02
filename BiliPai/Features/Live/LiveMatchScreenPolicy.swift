import Foundation

/// 上游 live/LiveMatchScreen.kt 的 Swift 对照：赛事列表页（进入即 start()；选中评分赛事 id>0 打开评分弹窗，选中赛季 id>0 打开赛季弹层并把回调透传同时复位；游戏或日期变化时网格回顶；顶部栏分类含「全部」0 号与各游戏项，强制关闭玻璃；游戏>0 时赛季选择按钮门控（加载中禁用并显示 w12_match_loading_seasons、失败显示 w12_match_seasons_retry 点击重试、否则 w12_match_select_season_rank），菜单空列表显示禁用的 w12_match_no_seasons，赛季项标题空回退 w12_match_season_id_fmt；游戏分类加载失败显示 w12_match_category_load_fallback 与重试 w12_retry；日期行左右各一天、显示按 LIVE_MATCH_DATE_FORMATTER、今天按钮在非今天时启用且文案 w12_today；标题 w12_match_title、返回 w12_back、官网 w12_match_official_home、刷新 w12_match_refresh_schedule（加载中禁用）、前一天 w12_match_prev_day、后一天 w12_match_next_day）。
let LIVE_MATCH_SCREEN_ALL_GAME_ID = 0
let LIVE_MATCH_DATE_PADDING_H_DP: Float = 8
let LIVE_MATCH_SECTION_PADDING_H_DP: Float = 16
let LIVE_MATCH_TITLE_RESOURCE = "w12_match_title"
let LIVE_MATCH_BACK_RESOURCE = "w12_back"
let LIVE_MATCH_OFFICIAL_HOME_RESOURCE = "w12_match_official_home"
let LIVE_MATCH_REFRESH_RESOURCE = "w12_match_refresh_schedule"
let LIVE_MATCH_PREV_DAY_RESOURCE = "w12_match_prev_day"
let LIVE_MATCH_NEXT_DAY_RESOURCE = "w12_match_next_day"
let LIVE_MATCH_TODAY_RESOURCE = "w12_today"
let LIVE_MATCH_ALL_RESOURCE = "w12_all"
let LIVE_MATCH_LOADING_SEASONS_RESOURCE = "w12_match_loading_seasons"
let LIVE_MATCH_SEASONS_RETRY_RESOURCE = "w12_match_seasons_retry"
let LIVE_MATCH_SELECT_SEASON_RESOURCE = "w12_match_select_season_rank"
let LIVE_MATCH_NO_SEASONS_RESOURCE = "w12_match_no_seasons"
let LIVE_MATCH_SEASON_ID_FMT = "w12_match_season_id_fmt"
let LIVE_MATCH_CATEGORY_FALLBACK_RESOURCE = "w12_match_category_load_fallback"
let LIVE_MATCH_RETRY_RESOURCE = "w12_retry"

func shouldOpenLiveMatchGradeDialogSpec(selectedGradeContest: Int64) -> Bool {
    selectedGradeContest > 0
}

func shouldOpenLiveMatchSeasonSheetSpec(selectedSeasonId: Int64) -> Bool {
    selectedSeasonId > 0
}

func shouldShowLiveMatchSeasonSelectorSpec(gameId: Int) -> Bool {
    gameId > 0
}

func resolveLiveMatchSeasonButtonResourceSpec(loading: Bool, hasError: Bool) -> String {
    if loading { return LIVE_MATCH_LOADING_SEASONS_RESOURCE }
    if hasError { return LIVE_MATCH_SEASONS_RETRY_RESOURCE }
    return LIVE_MATCH_SELECT_SEASON_RESOURCE
}

func isLiveMatchSeasonButtonEnabledSpec(loading: Bool) -> Bool {
    !loading
}

func resolveLiveMatchSeasonItemTitleSpec(title: String, seasonId: Int64) -> String {
    title.trimmingCharacters(in: .whitespaces).isEmpty ? "赛季 \(seasonId)" : title
}

func resolveLiveMatchGameTabOptionsCountSpec(gameCount: Int) -> Int {
    1 + max(gameCount, 0)
}

func resolveLiveMatchSeasonMenuActionSpec(seasonsError: String?) -> String {
    seasonsError != nil ? "retrySeasons" : "openMenu"
}

func shouldEnableLiveMatchRefreshSpec(loading: Bool) -> Bool {
    !loading
}

func shouldEnableLiveMatchTodayButtonSpec(currentDateIsToday: Bool) -> Bool {
    !currentDateIsToday
}

func resolveLiveMatchDateShiftSpec(direction: String, from: String) -> String {
    direction == "prev" ? "\(from)-1" : "\(from)+1"
}

func resolveLiveMatchBlurReadySpec(loading: Bool) -> Bool {
    !loading
}

func shouldResetLiveMatchGridOnChangeSpec(gameChanged: Bool, dateChanged: Bool) -> Bool {
    gameChanged || dateChanged
}

func shouldShowLiveMatchCategoryErrorSpec(gamesError: String?) -> Bool {
    gamesError != nil
}

func resolveLiveMatchSelectDateToTodaySpec() -> String {
    "today"
}

func shouldDismissLiveMatchSeasonSheetOnCallbackSpec() -> Bool {
    true
}

func resolveLiveMatchGradeSelectionAfterCallbackSpec() -> Int64 {
    0
}

func resolveLiveMatchSeasonSelectionAfterCallbackSpec() -> Int64 {
    0
}

func shouldUseLiveMatchNativeTabsSpec() -> Bool {
    true
}

func resolveLiveMatchGameTabIdSpec(index: Int) -> Int {
    index == 0 ? LIVE_MATCH_SCREEN_ALL_GAME_ID : index
}