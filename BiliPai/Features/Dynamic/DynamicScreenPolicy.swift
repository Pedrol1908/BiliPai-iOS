import Foundation

/// 上游 dynamic/DynamicScreen.kt 的 Swift 对照：动态页（两种布局：SIDEBAR 侧边 UP 主列表与 HORIZONTAL 顶部横向 UP 主列表；LocalDynamicScrollChannel 供底栏页内滚动；页面接收 viewModel、isCurrentPage、底栏页内搜索关键词通道、关注 UP 联想点击通道、视频/番剧/专栏/动态详情/用户/话题/话题关键词/直播/音乐/合集/课程/链接/保存动态/转私信/查重/返回/登录/首页/稍后再看/历史等回调，另接收发布页皮肤装饰与全局底栏模糊状态；六类页签索引：全部 0、视频 1、番剧 2、专栏 3、稍后再看、历史；九组瀑布流状态：全部、视频、番剧、专栏、稍后再看、历史各自独立，选中 UP 时 0/1/3 号页签改用按 selectedUserId 记忆的 UP 专属状态；另记侧栏与横向 UP 列表滚动状态；待分享动态、Snackbar 与 Bulletin 反馈）。
let DYNAMIC_SCREEN_SPEC_TAB_ALL = 0
let DYNAMIC_SCREEN_SPEC_TAB_VIDEO = 1
let DYNAMIC_SCREEN_SPEC_TAB_PGC = 2
let DYNAMIC_SCREEN_SPEC_TAB_ARTICLE = 3
let DYNAMIC_SCREEN_SPEC_TAB_WATCH_LATER = 4
let DYNAMIC_SCREEN_SPEC_TAB_HISTORY = 5

enum DynamicScreenSpecLayoutMode: String {
    case sidebar = "SIDEBAR"
    case horizontal = "HORIZONTAL"
}

struct DynamicScreenSpecParams: Equatable {
    var isCurrentPage: Bool = true
    var hasListScopedSearchChannel: Bool = false
    var hasDynamicUserSelectionChannel: Bool = false
    var hasPublishSkinDecoration: Bool = false
    var hasGlobalHazeState: Bool = false
    var selectedUserId: Int64? = nil
}

func resolveDynamicScreenSpecListStateKey(tab: Int, selectedUserId: Int64?) -> String {
    let userScope = selectedUserId.map { String($0) } ?? "all"
    return "user:" + userScope + ":tab:" + String(tab)
}

func shouldUseDynamicScreenSpecUserState(tab: Int, selectedUserId: Int64?) -> Bool {
    guard selectedUserId != nil else { return false }
    return tab == 0 || tab == 1 || tab == 3
}

func resolveDynamicScreenSpecListTabOrder() -> [Int] {
    [0, 1, 2, 3, DYNAMIC_SCREEN_SPEC_TAB_WATCH_LATER, DYNAMIC_SCREEN_SPEC_TAB_HISTORY]
}

func shouldShowDynamicScreenSpecFeedback(message: String) -> Bool {
    !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveDynamicScreenSpecLayoutMode(isWideLayout: Bool) -> DynamicScreenSpecLayoutMode {
    isWideLayout ? .sidebar : .horizontal
}

func shouldHandleDynamicScreenSpecPageActive(isCurrentPage: Bool) -> Bool {
    isCurrentPage
}

func resolveDynamicScreenSpecPendingShare(bvid: String, title: String) -> String {
    bvid + "|" + title
}

func resolveDynamicScreenSpecChannelTargets(hasListScopedSearchChannel: Bool, hasUserSelectionChannel: Bool) -> Int {
    (hasListScopedSearchChannel ? 1 : 0) + (hasUserSelectionChannel ? 1 : 0)
}