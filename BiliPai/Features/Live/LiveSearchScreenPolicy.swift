import Foundation

/// 上游 live/LiveSearchScreen.kt 的 Swift 对照：直播搜索页（ViewModel 含房间与用户两套结果与已提交关键词；用户键 uid>0 否则 -roomid；提交时先 trim 非空才生效，隐藏键盘清焦点并清空两套结果后按 keyword 并发加载两页并回顶；进入时若已提交且关键词变化则重载，否则未提交则聚焦输入框；清空同时重置输入、关键词、已提交词与两套结果；顶部清空按钮在输入为空时触发返回，否则清空并重新聚焦；数字关键词额外给「打开房间号」入口；页签为直播中/主播两类且带总数；标签选中同页回顶否则动画切换；状态栏回顶仅在弹簧非滚动时按 settledPage 回顶对应列表；搜索按钮在输入非空才启用；空输入提交无效；输入框占位 w12_live_search_hint、返回 w12_back、清空 w12_clear、搜索 w12_search、房间号入口 live_open_room_number）。
let LIVE_SEARCH_PAGE_COUNT = 2
let LIVE_SEARCH_INPUT_MIN_HEIGHT_DP: Float = 48
let LIVE_SEARCH_TAB_STREAMING_RESOURCE = "w12_live_tab_streaming"
let LIVE_SEARCH_TAB_HOSTS_RESOURCE = "w12_live_tab_hosts"
let LIVE_SEARCH_HINT_RESOURCE = "w12_live_search_hint"
let LIVE_SEARCH_BACK_RESOURCE = "w12_back"
let LIVE_SEARCH_CLEAR_RESOURCE = "w12_clear"
let LIVE_SEARCH_SEARCH_RESOURCE = "w12_search"
let LIVE_SEARCH_OPEN_ROOM_NUMBER_RESOURCE = "live_open_room_number"

func resolveLiveSearchUserKeySpec(uid: Int64, roomId: Int64) -> Int64 {
    uid > 0 ? uid : -roomId
}

func resolveLiveSearchSubmittedKeywordSpec(query: String) -> String? {
    let value = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return value.isEmpty ? nil : value
}

func shouldReloadLiveSearchOnEnterSpec(submittedKeyword: String, keyword: String) -> Bool {
    !submittedKeyword.isEmpty && submittedKeyword != keyword
}

func shouldFocusLiveSearchInputSpec(submitted: Bool) -> Bool {
    !submitted
}

func resolveLiveSearchClearButtonActionSpec(queryEmpty: Bool) -> String {
    queryEmpty ? "back" : "clearThenFocus"
}

func isLiveSearchSubmitEnabledSpec(query: String) -> Bool {
    !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveLiveSearchOpenRoomIdSpec(keyword: String) -> Int64? {
    if keyword.isEmpty || !keyword.allSatisfy({ $0.isNumber }) { return nil }
    guard let id = Int64(keyword), id > 0 else { return nil }
    return id
}

func shouldScrollLiveSearchToTopOnTabSpec(settledPage: Int, target: Int, isScrollInProgress: Bool) -> Bool {
    settledPage == target && !isScrollInProgress
}

func resolveLiveSearchTabIndexForScrollSpec(settledPage: Int) -> Int {
    settledPage == 0 ? 0 : 1
}

func resolveLiveSearchBlurReadySpec(roomLoading: Bool, userLoading: Bool) -> Bool {
    !roomLoading || !userLoading
}

func resolveLiveSearchUserFilterSpec(uid: Int64, roomId: Int64) -> Bool {
    uid > 0 || roomId > 0
}

func resolveLiveSearchTabCountSpec(roomTotal: Int?, userTotal: Int?) -> (rooms: Int, users: Int) {
    (roomTotal ?? 0, userTotal ?? 0)
}

func resolveLiveSearchKeywordStateAfterSubmitSpec() -> String {
    "clearResultThenSetKeyword"
}

func resolveLiveSearchInitialFocusSpec() -> Bool {
    true
}

func shouldHandleLiveSearchStatusBarTopSpec(enabled: Bool, pagerScrolling: Bool) -> Bool {
    enabled && !pagerScrolling
}